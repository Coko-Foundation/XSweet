# A PDF to HTML conversion library

This work will be based on the following PDF to XML libraries:

1. PDF to XML based on [pdfalto](https://github.com/kermitt2/pdfalto)
2. PDF to TEI-XML based on [grobid](https://github.com/kermitt2/grobid)

and the [TEI XSLT libraries](https://tei-c.org/release/doc/tei-xsl/)

We now have an alpha-release, a shell script for PDFALTO pipeline:

```
applications/pdf2html/scripts/pdf2html.sh sample1.pdf

```
The script runs from `git` root folder (of pdf2html branch) and shows-up the HTML in a few seconds in the browser