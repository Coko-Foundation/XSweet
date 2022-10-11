<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:alto="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		exclude-result-prefixes="#all">
  <xsl:output method="xml" indent="yes"/>
  <xsl:preserve-space elements="*"/>
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  
  <xsl:template match="alto:TextBlock[not(*)]" />
  
  <xsl:template match="alto:TextBlock[count(alto:TextLine) = 1
		       and count(alto:TextLine/alto:String) = 1 
		       and matches(alto:TextLine/alto:String/@CONTENT,'^[0-9]+$')]" />
  
  <xsl:template match="alto:TextBlock">
    <xsl:param name="cText" select="string-join(alto:TextLine/alto:String/@CONTENT,' ')"/>
    <xsl:choose>
      <xsl:when test="count(//alto:Page[count(alto:PrintSpace/alto:TextBlock[$cText=string-join(alto:TextLine/alto:String/@CONTENT,' ')]) &gt; 0]) &gt; 3">
	<header-footer><xsl:value-of select="$cText"/></header-footer>
      </xsl:when>
      <xsl:when test="count(alto:TextLine) &gt; 1 and count(alto:TextLine) &lt; 6">
	<xsl:copy>
	  <xsl:copy-of select="@*"/>
	  <xsl:apply-templates/>
	</xsl:copy>
      </xsl:when>
      <xsl:otherwise>
	<xsl:apply-templates/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="alto:TextLine[position() = 1
		       and count(alto:String) = 1
		       and matches(alto:String[1]/@CONTENT, '^[0-9]+$')
		       ]">
    <xsl:copy>
      <xsl:copy-of select="@*" />
      <xsl:attribute name="data-rm-class">
	<xsl:text>line-number</xsl:text>
      </xsl:attribute>
      <xsl:apply-templates />
    </xsl:copy>
  </xsl:template>
  
</xsl:stylesheet>
