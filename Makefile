.PHONY: install slides pdf html clean

install:
	npm install -g @marp-team/marp-cli

slides: pdf html

pdf:
	marp slides.md --pdf --output slides.pdf

html:
	marp slides.md --html --output slides.html

clean:
	rm -f slides.pdf slides.html
