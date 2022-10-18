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
  
  
  <xsl:template match="alto:PrintSpace">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:for-each-group select="alto:TextBlock" group-starting-with="*[number(@VPOS) &gt; number(preceding-sibling::alto:TextBlock[1]/@VPOS)+2]">
	<xsl:copy>
	  <xsl:copy-of select="@*"/> 
	  <xsl:apply-templates select="current-group()/*"/>
	</xsl:copy>
      </xsl:for-each-group>
      <xsl:apply-templates select="alto:Illustration" />
    </xsl:copy>
  </xsl:template>
  
</xsl:stylesheet>
