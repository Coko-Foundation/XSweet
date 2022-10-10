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
  
  <xsl:template match="alto:TextLine">
    <xsl:copy>
      <xsl:copy-of select="@*" />
      <xsl:attribute name="data-alto-above-space">
	<xsl:choose>
	  <xsl:when test="preceding-sibling::*[1]">
	    <xsl:value-of select="(@VPOS) - ((preceding-sibling::*[1]/@VPOS)+(preceding-sibling::*[1]/@HEIGHT))" />
	  </xsl:when>
	  <xsl:when test="../preceding-sibling::*[1]">
	    <xsl:value-of select="(@VPOS) - ((../preceding-sibling::*[1]/@VPOS)+(../preceding-sibling::*[1]/@HEIGHT))" />	  
	  </xsl:when>
	  <xsl:otherwise>
	    <xsl:text>0</xsl:text>
	  </xsl:otherwise>
	</xsl:choose>
      </xsl:attribute>
      <xsl:apply-templates />
    </xsl:copy>
  </xsl:template>

</xsl:stylesheet>
