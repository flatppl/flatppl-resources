CARDS := mount-wilson-1929 cobe-1996 arecibo-1989 principe-1919
SHEETS := mount-wilson-1929 cobe-1996 arecibo-principe
BUILD := ../build/postcards
PDFS := $(CARDS:%=$(BUILD)/%.pdf) $(CARDS:%=$(BUILD)/%-bleed.pdf) $(SHEETS:%=$(BUILD)/%-a4.pdf)
SOURCES := $(wildcard *.typ art/*.typ figures/*.csv models/*.flatppl qr/*.json) cards.json ../cheatsheets/examples/LICENSE.txt
COMPILE = typst compile --root .. --ignore-system-fonts --font-path ../cheatsheets/fonts --input id=$*

.PHONY: all check-pdfs
all: $(PDFS)

check-pdfs: $(PDFS)
	@set -e; for pdf in $(PDFS); do \
		pages=$$(LC_ALL=C pdfinfo "$$pdf" | awk '/^Pages:/ {print $$2}'); \
		if [ "$$pages" != 2 ]; then echo "$$pdf: expected two pages, found '$$pages'" >&2; exit 1; fi; \
	done
	@echo "Verified $(words $(PDFS)) two-page postcard PDFs."

$(BUILD):
	mkdir -p $@

$(BUILD)/%-bleed.pdf: card.typ $(SOURCES) | $(BUILD)
	$(COMPILE) --input format=bleed $< $@

$(BUILD)/%-a4.pdf: card.typ $(SOURCES) | $(BUILD)
	$(COMPILE) --input format=a4 $< $@

$(BUILD)/%.pdf: card.typ $(SOURCES) | $(BUILD)
	$(COMPILE) $< $@
