PREFIX?=$(HOME)
COMPLETION=$(HOME)/etc/bash_completion.d

install:
	mkdir -p $(HOME)/etc $(HOME)/bin $(COMPLETION)
	ln -sf $(CURDIR)/bin/mad $(HOME)/bin/mad
	cp -f etc/mad.conf $(PREFIX)/etc/mad.conf
	ln -sf $(CURDIR)/etc/bash_completion/mad $(COMPLETION)/mad

uninstall:
	rm -f $(HOME)/bin/mad
	rm -f $(PREFIX)/etc/mad.conf
	rm -f $(COMPLETION)/mad

.PHONY: install uninstall
