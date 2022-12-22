# XSLT scripts for converting MTEF MathType Equations XML format to OMML (Microsoft XML format for Math Equations) or LaTeX


Inserts MathType OLE's MTEF XML into imagedata element in `document.xml` and outputs it to STDOUT

```
./mtef4docx.rb path-to-unzipped-docx-folder/ 
```

Steps for running script (Linux):

1. `gem install mathtype`
2. `./mt2xml.rb test/280.bin|java -jar saxonica/saxon.jar -xsl:mtef2omml.xsl -s:-`
2. `./mt2xml.rb test/280.bin|java -jar saxonica/saxon.jar -xsl:mtef2tex.xsl -s:-`

To convert all files in `word/media` folder containing MathType OLEs use the shell script:

```
./mt2tex.sh word/media
```

or you can also use the ruby script:
```
./mtef2tex.rb path-to-DOCXML/word/media SAXON-JAR-PATH OUT-DIR
```
to do the same.
