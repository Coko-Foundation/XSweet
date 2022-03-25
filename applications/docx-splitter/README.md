# Docx splitter XML to XML scripts 

Splits document.xml into multiple chapter xml/html files with chapter-labels:

`toc.xml`, `document1.xml`, `document2.xml`, ...


```

calabash -i source="path-to-docx/word/document.xml" docx-splitter-for-xsweet.xpl


```

or


```

java -jar ~/saxonica/Saxon-HE-9.8.0-12.jar split-for-xsweet.xsl -s:path-to-docx/word/document.xml > toc.xml

```

Added splitter XSweet preprocessor shell script that runs like:

```
./splitter-chain.sh {docx-path}/word/document.xml

```

which can dove-tail into XSweet `execute-chain.sh`

For footnotes/endnotes to work properly we need to make some backward compatible modifications to `XSweet/applications/docx-extract/docx-html-extract.xsl` variables:

```
  <xsl:variable name="endnotes-file"  select="replace(document-uri(.),'document([0-9]*)[.]xml$','endnotes$1.xml')"/>
  <xsl:variable name="footnotes-file" select="replace(document-uri(.),'document([0-9]*)[.]xml$','footnotes$1.xml')"/>

```

