#!/usr/bin/env python3
# Put the ConfOS code check (confos-code.h) into the source of a program that executes files.
# SPDX-License-Identifier: MIT
# Usage: guard.py PROGRAM SOURCE-TREE
# Each change names an exact anchor in the source; if an anchor is not found exactly once, the
# patch fails instead of guessing. Ported from the stand (release 0.55): patch-flatpak-bash.py,
# patch-python-code.py, patch-perl-code.py, patch-tools-code.py, patch-make-code.py,
# patch-curl-config-draft.py; m4, bc/dc and readline are new.
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
prog, root = sys.argv[1], sys.argv[2]


PY_HELPER = """# ConfOS: the check of confos-code.h for modules of the standard library that read code from a
# descriptor they did not open through io.open_code (standard input).
# SPDX-License-Identifier: MIT
import os
import stat
import sys


def fd_allowed(fd):
    try:
        with open("/proc/self/attr/current", "rb") as f:
            if f.read().rstrip(b"\\n") == b"unconfined":
                return True
    except OSError:
        pass
    try:
        st = os.fstat(fd)
        if not stat.S_ISREG(st.st_mode):
            return True
        if not (os.fstatvfs(fd).f_flag & os.ST_NOEXEC):
            return True
    except OSError:
        pass
    sys.stderr.write("ConfOS: refused: this file is not recorded in the declaration (saved code input)\\n")
    sys.stderr.flush()
    return False
"""


def header(dest):
    shutil.copyfile(os.path.join(HERE, "confos-code.h"), os.path.join(root, dest))


def change(name, old, new):
    path = os.path.join(root, name)
    text = open(path, encoding="utf-8", errors="surrogateescape").read()
    if text.count(old) != 1:
        sys.exit(f"guard {prog}: {name}: expected exactly one anchor, found {text.count(old)}: {old!r}")
    os.chmod(path, os.stat(path).st_mode | 0o200)
    open(path, "w", encoding="utf-8", errors="surrogateescape").write(text.replace(old, new))


def include(name, anchor, hdr="confos-code.h"):
    change(name, anchor, anchor + f'\n#include "{hdr}"')


if prog == "bash":
    header("confos-code.h")
    for name in ("shell.c", "builtins/evalfile.c", "input.c"):
        text = open(os.path.join(root, name)).read()
        include(name, "#include <config.h>" if "#include <config.h>" in text else '#include "config.h"')
    # source / . / startup files / BASH_ENV / --rcfile
    change("builtins/evalfile.c", "if (fd < 0 || (fstat (fd, &finfo) == -1))",
           "if (fd < 0 || !confos_code_fd_allowed (fd) || (fstat (fd, &finfo) == -1))")
    # bash FILE
    change("shell.c", "  free (dollar_vars[0]);\n  dollar_vars[0] = exec_argv0",
           "  if (!confos_code_fd_allowed (fd))\n"
           "    { file_error (filename); close (fd); sh_exit (EX_NOINPUT); }\n\n"
           "  free (dollar_vars[0]);\n  dollar_vars[0] = exec_argv0")
    # the standard input when it is a saved file (bash < FILE)
    change("shell.c", "set_bash_input (void)\n{",
           "set_bash_input (void)\n{\n"
           "#if defined (BUFFERED_INPUT)\n"
           "  int confos_fd = interactive ? fileno (stdin) : default_buffered_input;\n"
           "#else\n"
           "  int confos_fd = fileno (default_input);\n"
           "#endif\n"
           "  if (!confos_code_fd_allowed (confos_fd))\n"
           "    { file_error (\"script input\"); sh_exit (EX_NOINPUT); }\n")
    # every refill of the parser from a buffered descriptor
    change("input.c", "  ssize_t nr;\n  off_t o;\n\n  CHECK_TERMSIG;",
           "  ssize_t nr;\n  off_t o;\n\n"
           "  if (bash_input.type == st_bstream &&\n"
           "      bp->b_fd == bash_input.location.buffered_fd &&\n"
           "      !confos_code_fd_allowed (bp->b_fd))\n"
           "    { file_error (\"script input\"); sh_exit (EX_NOINPUT); }\n"
           "  CHECK_TERMSIG;")

elif prog == "python":
    header("Include/confos-code.h")
    change("Lib/importlib/_bootstrap_external.py",
           "        data = self.get_data(path)\n        # Call _classify_pyc",
           "        with _io.open_code(path) as code_file:\n            data = code_file.read()\n        # Call _classify_pyc")
    for name in ("Objects/fileobject.c", "Python/pythonrun.c"):
        include(name, '#include "Python.h"')
    change("Objects/fileobject.c", "    return f;\n}\n\nPyObject *\nPyFile_OpenCode(",
           """    if (f) {
        int fd = PyObject_AsFileDescriptor(f);
        if (fd < 0 || !confos_code_fd_allowed(fd)) {
            Py_DECREF(f);
            errno = EACCES;
            return PyErr_SetFromErrnoWithFilenameObject(PyExc_PermissionError, path);
        }
    }
    return f;
}

PyObject *
PyFile_OpenCode(""")
    # Python 3.14 (LFS 13.1): the file runners return an object (NULL with the error set) and
    # their callers print the error; the interactive step returns an int (E_EOF ends the loop).
    for sig in ("_PyRun_AnyFile(FILE *fp, PyObject *filename, int closeit,\n               PyCompilerFlags *flags)",
                "_PyRun_SimpleFile(FILE *fp, PyObject *filename, int closeit,\n                  PyCompilerFlags *flags)",
                "_PyRun_File(FILE *fp, PyObject *filename, int start, PyObject *globals,\n            PyObject *locals, int closeit, PyCompilerFlags *flags)"):
        change("Python/pythonrun.c", sig + "\n{", sig + """\n{
    if (!confos_code_fd_allowed(fileno(fp))) {
        PyErr_SetFromErrnoWithFilenameObject(PyExc_PermissionError, filename);
        if (closeit) fclose(fp);
        return NULL;
    }
""")
    sig = "run_pyc_file(FILE *fp, PyObject *globals, PyObject *locals,\n             PyCompilerFlags *flags)"
    change("Python/pythonrun.c", sig + "\n{", sig + """\n{
    if (!confos_code_fd_allowed(fileno(fp))) {
        PyErr_SetFromErrno(PyExc_PermissionError);
        fclose(fp);
        return NULL;
    }
""")
    sig = "_PyRun_InteractiveOne(FILE *fp, PyObject *filename, PyCompilerFlags *flags)"
    change("Python/pythonrun.c", "static int\n" + sig + "\n{", "static int\n" + sig + """\n{
    if (!confos_code_fd_allowed(fileno(fp))) {
        PyErr_SetFromErrnoWithFilenameObject(PyExc_PermissionError, filename);
        PyErr_Print();
        return E_EOF;
    }
""")
    # PYTHONSTARTUP read by the new REPL (python3 -i on a terminal) and by python3 -m asyncio:
    # read through the checked opener (compile() reads the coding cookie from the bytes itself)
    change("Lib/_pyrepl/main.py", """        import tokenize
        with tokenize.open(startup_path) as f:
            startup_code = compile(f.read(), startup_path, "exec")""",
           """        import io
        with io.open_code(startup_path) as f:
            startup_code = compile(f.read(), startup_path, "exec")""")
    change("Lib/asyncio/__main__.py", """                    import tokenize
                    with tokenize.open(startup_path) as f:
                        startup_code = compile(f.read(), startup_path, "exec")""",
           """                    import io
                    with io.open_code(startup_path) as f:
                        startup_code = compile(f.read(), startup_path, "exec")""")
    # Since 0.80: modules of the standard library that run the content of a file named on their
    # command line, or commands read from standard input, without the checked opener.
    open(os.path.join(root, "Lib/_confos.py"), "w").write(PY_HELPER)
    change("Lib/doctest.py", """    with open(filename, encoding=encoding) as f:
        return f.read(), filename""", """    import io
    with io.TextIOWrapper(io.open_code(filename), encoding=encoding) as f:
        return f.read(), filename""")
    change("Lib/trace.py", "                with open(self.infile, 'rb') as f:\n                    counts, calledfuncs, callers = pickle.load(f)",
           "                with io.open_code(self.infile) as f:\n                    counts, calledfuncs, callers = pickle.load(f)")
    change("Lib/pickle.py", """        if fn == '-':
            obj = load(sys.stdin.buffer)
        else:
            with open(fn, 'rb') as f:
                obj = load(f)""", """        if fn == '-':
            import _confos
            if not _confos.fd_allowed(0):
                sys.exit(1)
            obj = load(sys.stdin.buffer)
        else:
            with io.open_code(fn) as f:
                obj = load(f)""")
    change("Lib/code.py", "        implementation.\n\n        \"\"\"\n        return input(prompt)",
           "        implementation.\n\n        \"\"\"\n        import _confos\n        if not _confos.fd_allowed(0):\n            raise EOFError\n        return input(prompt)")
    for name in ("Lib/cmd.py", "Lib/pdb.py"):
        text = open(os.path.join(root, name)).read()
        anchor = "            self.intro = intro\n        if self.intro:\n            self.message(str(self.intro))\n        stop = None\n        while not stop:\n" \
            if name == "Lib/pdb.py" else "            stop = None\n            while not stop:\n"
        ind = "        " if name == "Lib/pdb.py" else "            "
        change(name, anchor, anchor.replace(ind + "while not stop:\n", (
            ind + "try:\n" +
            ind + "    import _confos\n" +
            ind + "    if not _confos.fd_allowed(0 if self.use_rawinput else self.stdin.fileno()):\n" +
            ind + "        import os\n" +
            ind + "        os._exit(126)\n" +
            ind + "except (AttributeError, OSError, ValueError):\n" +
            ind + "    pass\n" +
            ind + "while not stop:\n")))
    # .pdbrc is code for the debugger: read it through the checked opener
    change("Lib/pdb.py", "with open(os.path.expanduser('~/.pdbrc'), encoding='utf-8') as rcFile:",
           "with io.TextIOWrapper(io.open_code(os.path.expanduser('~/.pdbrc')), encoding='utf-8') as rcFile:")
    change("Lib/pdb.py", 'with open(".pdbrc", encoding=\'utf-8\') as rcFile:',
           "with io.TextIOWrapper(io.open_code('.pdbrc'), encoding='utf-8') as rcFile:")

elif prog == "perl":
    header("confos-code.h")
    include("toke.c", '#include "perl.h"')
    for sig, stream in (("Perl_lex_start(pTHX_ SV *line, PerlIO *rsfp, U32 flags)", "rsfp"),
                        ("Perl_filter_read(pTHX_ int idx, SV *buf_sv, int maxlen)", "PL_parser ? PL_rsfp : NULL"),
                        ("S_filter_gets(pTHX_ SV *sv, STRLEN append)", "PL_rsfp")):
        change("toke.c", sig + "\n{", sig + "\n{\n"
               "    PerlIO *confos_input = " + stream + ";\n"
               "    if (confos_input && !confos_code_fd_allowed(PerlIO_fileno(confos_input)))\n"
               "        Perl_croak(aTHX_ \"Permission denied for saved code input\");\n")
    # the debugger reads Perl commands from standard input when there is no terminal, or from the
    # file named by PERLDB_OPTS="TTY=FILE": the check of confos-code.h in Perl (core Perl has no
    # fstatvfs: the mount of the descriptor is the longest mount point in /proc/self/mountinfo
    # that contains the path of the open descriptor; refused when that mount is noexec, or when
    # it cannot be found)
    change("lib/perl5db.pl", """        if ($console or (not defined($console))) {
            $IN = \\*IN;
            $OUT = \\*OUT;
        }""", """        if ($console or (not defined($console))) {
            $IN = \\*IN;
            $OUT = \\*OUT;
        }
        unless (DB::confos_code_fh_allowed($IN)) {
            print STDERR "ConfOS: refused: this file is not recorded in the declaration (saved code input)\\n";
            require POSIX;
            POSIX::_exit(126);
        }""")
    change("lib/perl5db.pl", "\nsub _DB__read_next_cmd\n", """\nsub confos_code_fh_allowed {
    my ($fh) = @_;
    if (open(my $label, '<', '/proc/self/attr/current')) {
        my $l = <$label>;
        close($label);
        return 1 if defined($l) && $l =~ /^unconfined\\n?\\z/;
    }
    return 1 unless -f $fh;
    my $path = readlink('/proc/self/fd/' . fileno($fh));
    return 0 unless defined $path;
    my ($best, $noexec) = (-1, 1);
    open(my $mi, '<', '/proc/self/mountinfo') or return 0;
    while (my $line = <$mi>) {
        my @f = split(' ', $line);
        my $mp = $f[4];
        $mp =~ s/\\\\([0-7]{3})/chr(oct($1))/ge;
        next unless $path eq $mp || $mp eq '/' || index($path, $mp . '/') == 0;
        next if length($mp) < $best;
        ($best, $noexec) = (length($mp), ($f[5] =~ /(?:^|,)noexec(?:,|$)/) ? 1 : 0);
    }
    close($mi);
    return !$noexec;
}

sub _DB__read_next_cmd
""")

elif prog == "gawk":
    header("confos-code.h")
    for name in ("awkgram.y", "awkgram.c"):
        include(name, '#include "awk.h"')
        change(name, "\t\tsourcefile->fd = fd;",
               "\t\tif (!confos_code_fd_allowed(fd))\n"
               "\t\t\tfatal(\"saved code input: Permission denied\");\n\t\tsourcefile->fd = fd;")

    # the debugger: -D FILE, its "source FILE" command and ./.gawkrc (open_readfd), and its
    # commands from standard input (they include "eval")
    include("debug.c", '#include "awk.h"')
    change("debug.c", """	else if (os_isdir(fd)) {
		(void) close(fd);
		errno = EISDIR;
		return INVALID_HANDLE;
	}""", """	else if (os_isdir(fd)) {
		(void) close(fd);
		errno = EISDIR;
		return INVALID_HANDLE;
	}
	else if (!confos_code_fd_allowed(fd)) {
		(void) close(fd);
		errno = EACCES;
		return INVALID_HANDLE;
	}""")
    change("debug.c", "	input_fd = fileno(stdin);\n	out_fp = stdout;",
           "	input_fd = fileno(stdin);\n	if (!confos_code_fd_allowed(input_fd))\n		exit(EXIT_FATAL);\n	out_fp = stdout;")

elif prog == "sed":
    header("sed/confos-code.h")
    include("sed/compile.c", '#include "sed.h"')
    change("sed/compile.c", "  cur_input.name = cmdfile;",
           "  if (!confos_code_fd_allowed(fileno(prog.file)))\n"
           "    panic(\"saved code input: Permission denied\");\n  cur_input.name = cmdfile;")

elif prog == "make":
    header("src/confos-code.h")
    shutil.copyfile(os.path.join(HERE, "make-code-policy.h"), os.path.join(root, "src/make-code-policy.h"))
    for name in ("src/main.c", "src/read.c"):
        include(name, '#include "makeint.h"', "make-code-policy.h")
    change("src/read.c", "  /* Success; clear errno.  */",
           "  if (!confos_make_fd_allowed(fileno(ebuf.fp)))\n"
           "    O (fatal, reading_file, \"saved code input: Permission denied\");\n\n"
           "  /* Success; clear errno.  */")
    change("src/main.c", "            outfile = get_tmpfile (&newnm);",
           "            outfile = confos_make_stdin_open (&newnm);")
    change("src/main.c", "            fclose (outfile);",
           "            if (confos_make_stdin_finish(outfile) != 0)\n"
           "              O (fatal, NILF, \"cannot seal stdin makefile\");")
    change("src/main.c", """      const char *nm = makefiles->list[stdin_offset];
      int r = 0;

      stdin_offset = -1;
      EINTRLOOP(r, unlink (nm));
      if (r < 0 && errno != ENOENT && !handling_fatal_signal)
        perror_with_name (_("unlink (temporary file): "), nm);""",
           """      /* Checked stdin has anonymous storage, reclaimed on exit. */
      stdin_offset = -1;""")

elif prog == "curl":
    header("src/confos-code.h")
    include("src/tool_parsecfg.c", '#include "tool_util.h"')
    change("src/tool_parsecfg.c", "  if(file) {\n    char *line;",
           """  /* Configuration files are saved behaviour inputs: check the descriptor that is read. */
  if(file && !confos_code_fd_allowed(fileno(file))) {
    if(file != stdin)
      fclose(file);
    free(pathalloc);
    return 1;
  }

  if(file) {
    char *line;""")

elif prog == "m4":
    # input files, include/sinclude, frozen state (-R): every file m4 reads as its program
    header("src/confos-code.h")
    include("src/path.c", '#include "m4.h"')
    change("src/path.c", """          fclose (fp);
          errno = EISDIR;
          return NULL;
        }
    }
  return fp;""", """          fclose (fp);
          errno = EISDIR;
          return NULL;
        }
      if (!confos_code_fd_allowed (fd))
        {
          fclose (fp);
          errno = EACCES;
          return NULL;
        }
    }
  return fp;""")
    include("src/m4.c", '#include "m4.h"')
    change("src/m4.c", """      push_file (stdin, "stdin", false);""",
           """      if (!confos_code_fd_allowed (fileno (stdin)))
        {
          error (0, EACCES, _("cannot open `%s'"), name);
          retcode = EXIT_FAILURE;
          return;
        }
      push_file (stdin, "stdin", false);""")

elif prog == "readline":
    # init files of readline: INPUTRC, ~/.inputrc, /etc/inputrc, "$include", bash's "bind -f".
    # Their macros are typed into the program as if by the person, so a saved init file is a
    # file run as code (the stand already closed ~/.inputrc as a startup file).
    header("confos-code.h")
    include("bind.c", '#include "posixstat.h"')
    change("bind.c", "  if ((file < 0) || (fstat (file, &finfo) < 0))",
           "  if ((file < 0) || !confos_code_fd_allowed (file) || (fstat (file, &finfo) < 0))")

elif prog == "bc":
    # program files of bc and dc (dc's "!" runs a shell command)
    header("include/confos-code.h")
    include("src/read.c", "#include <vm.h>")
    change("src/read.c", """	if (BC_ERR(fd < 0)) bc_verr(BC_ERR_FATAL_FILE_ERR, path);
""", """	if (BC_ERR(fd < 0)) bc_verr(BC_ERR_FATAL_FILE_ERR, path);
	if (BC_ERR(!confos_code_fd_allowed(fd))) bc_verr(BC_ERR_FATAL_FILE_ERR, path);
""")
    # standard input: the program text when no file is named, and dc "?" / bc read() at run time
    change("src/read.c", "	// Loop until we have something.\n	while (!done)\n",
           "	if (!confos_code_fd_allowed(STDIN_FILENO)) exit(1);\n\n	// Loop until we have something.\n	while (!done)\n")

elif prog == "dropbear":
    # Means of login are settings (Section 5.3): the server reads the keys of an account only from
    # /etc/dropbear/authorized_keys/<account>, which confos renders from "authorized-key" lines,
    # never from the account's home folder.
    change("src/svr-authpubkey.c", """	dir = expand_homedir_path_home(svr_opts.authorized_keys_dir,
				       ses.authstate.pw_dir);

	/* allocate max required pathname storage,
	 * = dir + "/" + "authorized_keys" + '\\0' */;
	len = strlen(dir) + strlen(filename) + 2;
	pathname = m_malloc(len);
	snprintf(pathname, len, "%s/%s", dir, filename);
	m_free(dir);
	return pathname;""", """	(void)dir;
	(void)filename;
	len = strlen("/etc/dropbear/authorized_keys/") + strlen(ses.authstate.pw_name) + 1;
	pathname = m_malloc(len);
	snprintf(pathname, len, "/etc/dropbear/authorized_keys/%s", ses.authstate.pw_name);
	return pathname;""")

elif prog == "squashfs-tools":
    # a pseudo file (-pf FILE) may name commands that mksquashfs runs through /bin/sh -c
    header("squashfs-tools/confos-code.h")
    include("squashfs-tools/pseudo.c", "#include <unistd.h>")
    change("squashfs-tools/pseudo.c", """				"because %s\\n", filename, strerror(errno));
			return FALSE;
		}
	}
""", """				"because %s\\n", filename, strerror(errno));
			return FALSE;
		}
	}
	if(!confos_code_fd_allowed(fileno(fd))) {
		ERROR("Pseudo file \\"%s\\" refused: it can run commands and "
			"is not recorded in the declaration\\n", filename);
		return FALSE;
	}
""")

elif prog == "e2fsprogs":
    # debugfs: a command file (-f FILE, -f -) and commands from standard input; a line "!cmd" goes
    # to system()
    header("debugfs/confos-code.h")
    include("debugfs/debugfs.c", '#include "debugfs.h"')
    change("debugfs/debugfs.c", """		f = fopen(cmd_file, "r");
		if (!f) {
			perror(cmd_file);
			exit(1);
		}
	}""", """		f = fopen(cmd_file, "r");
		if (!f) {
			perror(cmd_file);
			exit(1);
		}
	}
	if (!confos_code_fd_allowed(fileno(f)))
		exit(1);""")
    change("debugfs/debugfs.c", "		ss_listen(ss_sci_idx);",
           "		if (confos_code_fd_allowed(fileno(stdin)))\n			ss_listen(ss_sci_idx);\n		else\n			exit_status = 1;")

elif prog == "procps-ng":
    # top: "pipe" entries of the Inspect section of a saved toprc are commands run through popen;
    # they are dropped when the toprc is not recorded (the rest of the toprc is settings)
    header("src/top/confos-code.h")
    include("src/top/top.c", '#include "top.h"')
    change("src/top/top.c", """         case 'P':
            iT(func) = insp_do_pipe;
            break;""", """         case 'P':
            if (!confos_code_fd_allowed(fileno(fp))) { Rc_questions = 1; nxtLINE; }
            iT(func) = insp_do_pipe;
            break;""")

elif prog == "autoconf":
    # autom4te loads its cache index autom4te.cache/requests with a Perl string eval, which the
    # lexer check of perl does not see: the check of confos-code.h in Perl on the open file
    change("lib/Autom4te/C4che.pm", """  my $contents = join "", $file->getlines;

  eval $contents;""", """  die "ConfOS: refused: this file is not recorded in the declaration (saved code input): $fname\\n"
    unless _confos_code_fh_allowed ($file);
  my $contents = join "", $file->getlines;

  eval $contents;""")
    change("lib/Autom4te/C4che.pm", "# LOAD ($FILE)\n", """sub _confos_code_fh_allowed ($)
{
  my ($fh) = @_;
  if (open (my $label, '<', '/proc/self/attr/current'))
    {
      my $l = <$label>;
      close ($label);
      return 1 if defined ($l) && $l =~ /^unconfined\\n?\\z/;
    }
  return 1 unless -f $fh;
  my $path = readlink ('/proc/self/fd/' . fileno ($fh));
  return 0 unless defined $path;
  my ($best, $noexec) = (-1, 1);
  open (my $mi, '<', '/proc/self/mountinfo') or return 0;
  while (my $line = <$mi>)
    {
      my @f = split (' ', $line);
      my $mp = $f[4];
      $mp =~ s/\\\\([0-7]{3})/chr (oct ($1))/ge;
      next unless $path eq $mp || $mp eq '/' || index ($path, $mp . '/') == 0;
      next if length ($mp) < $best;
      ($best, $noexec) = (length ($mp), ($f[5] =~ /(?:^|,)noexec(?:,|$)/) ? 1 : 0);
    }
  close ($mi);
  return !$noexec;
}

# LOAD ($FILE)
""")

else:
    sys.exit(f"guard: unknown program {prog}")
print(f"guard {prog}: applied")
