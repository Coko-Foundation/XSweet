# A PDF to HTML conversion library

This work will be based on the following PDF to XML libraries:

1. PDF to XML based on [pdfalto](https://github.com/kermitt2/pdfalto)
2. PDF to TEI-XML based on [grobid](https://github.com/kermitt2/grobid)

and the [TEI XSLT libraries](https://tei-c.org/release/doc/tei-xsl/)

Shell script for converting sample PDF to ALTO-XML and TEI-XML:

```
$PATH-TO-PDF-ALTO/pdfalto samples/sample1.pdf samples/sample1.alto.xml

java -jar $PATH-TO-GROBID/grobid-core/build/libs/grobid-core-0.7.1-SNAPSHOT-onejar.jar -dIn samples/ -dOut samples/ -exe processFullText

```