PREFIX?=$(HOME)
ifeq ($(shell uname), Linux)
COMPLETION=/etc/bash_completion.d
else
COMPLETION=$(PREFIX)/etc/bash_completion.d
endif

install:
	mkdir -p $(PREFIX)/etc $(PREFIX)/bin $(COMPLETION)
	cp -f bin/mad $(PREFIX)/bin/mad
	cp -f etc/mad.conf $(PREFIX)/etc/mad.conf
	cp -f etc/bash_completion/mad $(COMPLETION)/mad

uninstall:
	rm -f $(PREFIX)/bin/mad
	rm -f $(PREFIX)/etc/mad.conf
	rm -f $(COMPLETION)/mad

.PHONY: install uninstall
