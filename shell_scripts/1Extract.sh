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
