<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		xmlns:fn="http://www.w3.org/2005/xpath-functions"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml"/>
  <xsl:param name="scb-annotation-data" select="fn:json-to-xml(fn:unparsed-text('/tmp/sciencebeam-data/response.json'))"  as="document-node()"/>
  <xsl:param name="scb-data">
    <document>
      <head>
	<title>
	  <xsl:apply-templates  mode="scb" select="$scb-annotation-data//fn:array[@key='annotations']/fn:array/fn:array[fn:string[position() = 2 and matches(.,'^(B|I)-.title')]]/fn:string[position() = 1]" />
	</title>
	<authors>
	  <xsl:apply-templates  mode="scb" select="$scb-annotation-data//fn:array[@key='annotations']/fn:array/fn:array[fn:string[position() = 2 and matches(.,'^(B|I)-.author')]]/fn:string[position() = 1]" />
	</authors>
	<affiliation>
	  <xsl:apply-templates  mode="scb" select="$scb-annotation-data//fn:array[@key='annotations']/fn:array/fn:array[fn:string[position() = 2 and matches(.,'^(B|I)-.affiliation')]]/fn:string[position() = 1]" />
	</affiliation>
      </head>
    </document>
  </xsl:param>
  <!--xsl:template match="/">
    <xsl:copy-of select="$scb-data"/>
  </xsl:template-->
  <xsl:template match="fn:string" mode="scb">
    <xsl:if test="(position() &gt; 1) and not(matches(.,'^[,;:.0-9]+$'))">
      <xsl:text>&#x20;</xsl:text>
    </xsl:if>
    <xsl:apply-templates  mode="scb"/>
  </xsl:template>
</xsl:stylesheet>
