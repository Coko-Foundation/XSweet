# A PDF to HTML conversion library

This work will be based on the following PDF to XML/JSON libraries:

1. PDF to XML based on [pdfalto](https://github.com/kermitt2/pdfalto)
2. XSLT scripts of `pdf2html` branch of XSweet 
3. Sciencebeam-parser: https://gitlab.coko.foundation/sciencebeam/sciencebeam-parser

The `pdf2html` conversion is an XSLT script that converts the document into HTML (based on ALTOXML produced by `pdfalto`).
It uses `sciencebeam-parser` webservices to get semantically-enriched fragments of the article as part of it's `auto-tag` XSLT pipeline.
Philosophically, this manages the contradiction between form (layout) and content (semantic document), with the layout being the backbone and semantics being a superstrucure constructed on top.

We now have an alpha-release of two versions:

```
applications/pdf2html/scripts/pdf2html-scb.sh $path-to-pdf/sample1.pdf

```

and

```
applications/pdf2html/scripts/pdf2html.sh $path-to-pdf/sample1.pdf
```

We assume that `sciencebeam-parser` docker webservice is up and running.
The shell script runs from `git` root folder (of `pdf2html` branch) and shows-up the HTML in a few seconds in the browser