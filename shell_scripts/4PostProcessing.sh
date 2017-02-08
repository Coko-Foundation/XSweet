#!/bin/bash
# For producing HTML5 ../outputs via XSweet XSLT from sources extracted from .docx (Office Open XML)

# $DOCNAME is any short identifier
P=$1
DOCNAME=$2
# $DOCXdocumentXML is the 'word/document.xml' file extracted (unzipped) from a .docx file
# (Also, its neighbor files from the .docx package should be available.)
# DOCXdocumentXML=$2

# Bind $DOCXdocumentXML and $DOCNAME via $1 and $2 and try
# CL > ./ExtractandRefine.sh yourdocumentname path/to/your/document.xml
# (Which would make it possible to call this script from another one
# and even loop over file sets.)

# Note Saxon is included with this distribution, qv for license.
saxonHE="java -jar ../lib/SaxonHE9-7-0-8J/saxon9he.jar"  # SaxonHE (XSLT 2.0 processor)
EXTRACT="../applications/docx-extract/docx-html-extract.xsl"                       # "Extraction" stylesheet
NOTES="../applications/docx-extract/handle-notes.xsl"                            # "Refinement" stylesheets
SCRUB="../applications/docx-extract/scrub.xsl"
JOIN="../applications/docx-extract/join-elements.xsl"
COLLAPSEPARA="../applications/docx-extract/collapse-paragraphs.xsl"

DIGESTPARA="../applications/header-promote/digest-paragraphs.xsl"
MAKEHEADERXSLT="../applications/header-promote/make-header-escalator-xslt.xsl"
FINALRINSE="../applications/html-polish/final-rinse.xsl"

EDITORIANOTES="../applications/typescript/editoria-notes.xsl"
EDITORIABASIC="../applications/typescript/editoria-basic.xsl"
EDITORIAREDUCE="../applications/typescript/editoria-reduce.xsl"

TEXT="../applications/produce-plaintext/plaintext.xsl"
ANALYZE="../applications/produce-analysis/html-analysis.xsl"
CSS="../applications/css-abstract/css-abstract.xsl"

# Intermediate and final ../outputs (serializations) are all left on the file system.

$saxonHE -xsl:$EXTRACT -s:$P/$DOCNAME/word/document.xml      -o:../outputs/$DOCNAME-1EXTRACTED.html
echo Made $DOCNAME-1EXTRACTED.html

$saxonHE -xsl:$NOTES -s:../outputs/$DOCNAME-1EXTRACTED.html -o:../outputs/$DOCNAME-2NOTES.html
echo Made $DOCNAME-2NOTES.html

$saxonHE -xsl:$SCRUB -s:../outputs/$DOCNAME-2NOTES.html -o:../outputs/$DOCNAME-3SCRUBBED.html
echo Made $DOCNAME-3SCRUBBED.html

$saxonHE -xsl:$JOIN -s:../outputs/$DOCNAME-3SCRUBBED.html -o:../outputs/$DOCNAME-4JOINED.html
echo Made $DOCNAME-4JOINED.html

$saxonHE -xsl:$COLLAPSEPARA -s:../outputs/$DOCNAME-4JOINED.html -o:../outputs/$DOCNAME-5COLLAPSED.html
echo Made $DOCNAME-5COLLAPSED.html



$saxonHE -xsl:$DIGESTPARA -s:../outputs/$DOCNAME-5COLLAPSED.html -o:../outputs/$DOCNAME-6DIGESTEDPARA.html
echo Made $DOCNAME-6DIGESTEDPARA.html

$saxonHE -xsl:$MAKEHEADERXSLT -s:../outputs/$DOCNAME-6DIGESTEDPARA.html -o:../outputs/$DOCNAME-7BESPOKEHEADERXSLT.xsl
echo Made $DOCNAME-7BESPOKEHEADERXSLT.xsl

HEADERXSL="../outputs/$DOCNAME-7BESPOKEHEADERXSLT.xsl"

$saxonHE -xsl:$HEADERXSL -s:../outputs/$DOCNAME-5COLLAPSED.html -o:../outputs/$DOCNAME-8HEADERSPROMOTED.html
echo Made $DOCNAME-8HEADERSPROMOTED.html

$saxonHE -xsl:$FINALRINSE -s:../outputs/$DOCNAME-8HEADERSPROMOTED.html -o:../outputs/$DOCNAME-9RINSED.html
echo Made $DOCNAME-9RINSED.html



$saxonHE -xsl:$EDITORIANOTES -s:../outputs/$DOCNAME-9RINSED.html -o:../outputs/$DOCNAME-10EDITORIANOTES.html
echo Made $DOCNAME-10EDITORIANOTES.html

$saxonHE -xsl:$EDITORIABASIC -s:../outputs/$DOCNAME-10EDITORIANOTES.html -o:../outputs/$DOCNAME-11EDITORIABASIC.html
echo Made $DOCNAME-11EDITORIABASIC.html

$saxonHE -xsl:$EDITORIAREDUCE -s:../outputs/$DOCNAME-11EDITORIABASIC.html -o:../outputs/$DOCNAME-12EDITORIAREDUCE.html
echo Made $DOCNAME-12EDITORIAREDUCE.html



$saxonHE -xsl:$TEXT -s:../outputs/$DOCNAME-9RINSED.html -o:../outputs/$DOCNAME-13TEXT.txt
echo Made $DOCNAME-13TEXT.txt

$saxonHE -xsl:$ANALYZE -s:../outputs/$DOCNAME-9RINSED.html -o:../outputs/$DOCNAME-14ANALYSIS.txt
echo Made $DOCNAME-14ANALYSIS.html

$saxonHE -xsl:$CSS -s:../outputs/$DOCNAME-9RINSED.html -o:../outputs/$DOCNAME-15CSS.html
echo Made $DOCNAME-15CSS.html
