# Install tprompt, man pages, and common developer targets.
PREFIX  ?= /usr/local
BINDIR  ?= $(PREFIX)/bin
MANDIR  ?= $(PREFIX)/share/man
MAN1DIR ?= $(MANDIR)/man1

.PHONY: all help man install uninstall test check completion clean docs docs-serve docs-open

all: man

help:
	@echo "tprompt Makefile targets:"
	@echo "  make help         show this help"
	@echo "  make all          build man pages (default)"
	@echo "  make man          generate man/*.1 from man/*.1.md (needs pandoc)"
	@echo "  make install      install tprompt and man pages into PREFIX ($(PREFIX))"
	@echo "  make uninstall    remove installed files from PREFIX"
	@echo "  make test         run the test suite (t/run.sh)"
	@echo "  make check        alias for make test"
	@echo "  make completion   print bash completion script (requires tprompt on PATH)"
	@echo "  make docs         build the mdbook into docs/mdbook/book"
	@echo "  make docs-serve   serve the mdbook and open it in a browser (mdbook serve --open)"
	@echo "  make clean        remove generated man pages"
	@echo ""
	@echo "Variables: PREFIX=$(PREFIX) DESTDIR=$(DESTDIR) BINDIR=$(BINDIR) MANDIR=$(MANDIR)"

man: man/tprompt.1 man/tprompt-spec-forms.1 man/tprompt-wizard.1

man/tprompt.1: man/tprompt.1.md
	pandoc $< -s -t man -o $@

man/tprompt-spec-forms.1: man/tprompt-spec-forms.1.md
	pandoc $< -s -t man -o $@

install: man
	install -d $(DESTDIR)$(BINDIR)
	install -m 755 tprompt $(DESTDIR)$(BINDIR)/tprompt
	install -m 755 tprompt-wizard $(DESTDIR)$(BINDIR)/tprompt-wizard
	install -d $(DESTDIR)$(MAN1DIR)
	install -m 644 man/tprompt.1 $(DESTDIR)$(MAN1DIR)/tprompt.1
	install -m 644 man/tprompt-spec-forms.1 $(DESTDIR)$(MAN1DIR)/tprompt-spec-forms.1
	install -m 644 man/tprompt-wizard.1 $(DESTDIR)$(MAN1DIR)/tprompt-wizard.1

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/tprompt
	rm -f $(DESTDIR)$(BINDIR)/tprompt-wizard
	rm -f $(DESTDIR)$(MAN1DIR)/tprompt.1
	rm -f $(DESTDIR)$(MAN1DIR)/tprompt-spec-forms.1
	rm -f $(DESTDIR)$(MAN1DIR)/tprompt-wizard.1

test:
	sh t/run.sh

check: test

completion:
	@tprompt --completion bash

docs:
	mdbook build docs/mdbook

docs-serve docs-open:
	mdbook serve docs/mdbook --open

clean:
	rm -f man/tprompt.1 man/tprompt-spec-forms.1

man/tprompt-wizard.1: man/tprompt-wizard.1.md
	pandoc $< -s -t man -o $@
