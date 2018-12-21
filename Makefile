PROJECT:=Workbook
CURRENT_BRANCH=master
IMAGE_DIR := images
WIKI_URL := https://github.com/alecthegeek/DockerSimpleDemo/wiki

.SUFFIXES:
.PHONY: clean all wc pdf html plain pmd wiki preview publish

ifeq ("$(OS)","Windows_NT")  # from env
  ${error Windows not supported}
else
  UNAME_O := ${shell uname -s}
  ifneq (,${findstring Linux,$(UNAME_O)})
    GOLLUM:=[g]ollum
    OPEN:=/usr/bin/xdg-open
  else ifneq (,${findstring Darwin,$(UNAME_O)})
    GOLLUM:=[p]uma  # Different name on macOS
    OPEN:=/usr/bin/open
  else
    ${error $(UNAME_O) not supported}
  endif
endif

THISMAKEFILE := $(lastword $(MAKEFILE_LIST))

all: pdf html

word: $(PROJECT).docx  $(THISMAKEFILE)
wiki: workbook/$(PROJECT).md workbook/_Sidebar.md
publish: wiki


publish:
	git commit -m "About to publish"
	git push

clean:
	@-rm -vf $(PROJECT).{pdf,html,pmd,docx} article/$(PROJECT).md images/toolsInUse2PDF.png images/toolsInUse2GitHub.png

# Create a GitHub markdown file by running m4
%.md: %.m4 $(THISMAKEFILE)
	m4 -P $< > $@

wc: workbook/$(PROJECT).md
	@echo Word count: $$(pandoc $(PANDOC_FLAGS) -t plain  $< | wc -w)

$(PROJECT).docx: $(PROJECT).pmd $(THISMAKEFILE)
	pandoc $(PANDOC_WORD_FLAGS) $< -o $@

$(PROJECT).txt: $(PROJECT).pmd $(THISMAKEFILE)
	pandoc $(PANDOC_FLAGS) -t plain $< -o $@

# Create a PDF from Pandoc Markdown file
$(PROJECT).pdf: $(PROJECT).pmd $(THISMAKEFILE) 
	pandoc $(PANDOC_PDF_FLAGS) $< -o $@

# Create a GitHub markdown file by running Pandoc
$(PROJECT).md: $(PROJECT).pmd$(THISMAKEFILE)
	# Fix the image links
	pandoc $(PANDOC_MD_FLAGS) -o $@ $<
	git add $@

# If main artcle updated regen the TOC
_Sidebar.md: article/$(PROJECT).md
	gh-md-toc $< > $@
	git add $@

preview: wiki
	-git commit -m "Committed for preview"
	ps -u $(USER) | awk '/$(GOLLUM)/ {print("kill " $$2)}'; \
	gollum --ref $(CURRENT_BRANCH) > /tmp/gollum.log 2>&1 & \
	echo Starting gollum; \
	sleep 4; \
	$(OPEN) http://localhost:4567/

