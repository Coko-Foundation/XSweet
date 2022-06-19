PDFALTO="${HOME}/github/pdfalto/pdfalto"
SAXON="lib/SaxonHE9-9-1-1J/saxon9he.jar"
pdf=$1
xml=$(echo "${pdf}"|grep -oP "[^\/]+$"|sed "s/[.]pdf/.xml/i")
echo "xml:${xml}"
html=$(echo "${xml}"|sed "s/[.]xml/.html/i")
echo "html:${html}"
mkdir /tmp/alto-out/
$PDFALTO -noImage -fullFontName $pdf /tmp/alto-out/$xml
java -jar $SAXON -xsl:applications/pdf2html/PIPELINE.xsl /tmp/alto-out/$xml > /tmp/alto-out/$html
brave-browser /tmp/alto-out/$html

