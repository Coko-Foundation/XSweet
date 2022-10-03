<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		xmlns:fn="http://www.w3.org/2005/xpath-functions"
		xmlns:fnc="http://www.xsweet.org/2022/ext"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml" indent="no"/>
  <!--xsl:param name="scb-annotation-data" select="fn:json-to-xml(fn:unparsed-text('scripts/scb-data/response.json'))"  as="document-node()"/-->
  <xsl:param name="scb-annotation-data" select="fn:json-to-xml(fn:unparsed-text('/tmp/sciencebeam-data/response.json'))"  as="document-node()"/>
  <xsl:param name="title">
    <xsl:apply-templates  mode="scb" select="$scb-annotation-data//fn:array[@key='annotations']/fn:array/fn:array[fn:string[position() = 2 and matches(.,'^(B|I)-.title')]]/fn:string[position() = 1]" />
  </xsl:param>
  <xsl:param name="authors">
    <xsl:apply-templates  mode="scb" select="$scb-annotation-data//fn:array[@key='annotations']/fn:array/fn:array[fn:string[position() = 2 and matches(.,'^(B|I)-.author')]]/fn:string[position() = 1]" />
  </xsl:param>
  <xsl:param name="affiliation">
    <xsl:apply-templates  mode="scb" select="$scb-annotation-data//fn:array[@key='annotations']/fn:array/fn:array[fn:string[position() = 2 and matches(.,'^(B|I)-.affiliation')]]/fn:string[position() = 1]" />
  </xsl:param>
  <xsl:param name="scb-data">
    <document>
      <head>
	<title>
	  <xsl:copy-of select="fnc:getItems($title)" />
	</title>
	<authors>
	  <xsl:copy-of select="fnc:getItems($authors)" />
	</authors>
	<affiliation>
	  <xsl:copy-of select="fnc:getItems($affiliation)" />
	</affiliation>
      </head>
    </document>
  </xsl:param>
  <!--xsl:template match="/">
    <xsl:copy-of select="$scb-data//title"/>
    <xsl:copy-of select="$scb-data//authors"/>
    <xsl:copy-of select="$scb-data//affiliation"/>
  </xsl:template-->
  <xsl:template match="fn:string" mode="scb">
    <xsl:param name="tag" select="following-sibling::fn:string[1]" />
    <xsl:if test="matches($tag,'^B-')">
      <xsl:text>_BeginTag_</xsl:text>
    </xsl:if>
    <xsl:if test="(position() &gt; 1) and not(matches(.,'^[,;:.0-9]+$'))">
      <xsl:text>&#x20;</xsl:text>
    </xsl:if>
    <xsl:apply-templates  mode="scb"/>
  </xsl:template>
  <xsl:function name="fnc:getItems">
    <xsl:param name="tag" />
    <xsl:for-each select="tokenize($tag,'_BeginTag_')">
      <xsl:if test="position() &gt; 1">
	<item>
	  <xsl:value-of select="normalize-space(.)" />
	</item>
      </xsl:if>
    </xsl:for-each>
  </xsl:function>
</xsl:stylesheet>
