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
  <xsl:template match="/|node()|*|@*" mode="block">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" mode="block"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="alto:PrintSpace">
    <xsl:for-each-group select="*" group-starting-with="*[not(preceding-sibling::*[1]) 
                                                          or (@HPOS) &lt; (preceding-sibling::*[1]/@HPOS) + (preceding-sibling::*[1]/@WIDTH) - 12]">
      <TextBlock HPOS="{current-group()[1]/@HPOS}" WIDTH="{current-group()[1]/@WIDTH}" pHPOS="{(preceding-sibling::*[1]/@HPOS) + (preceding-sibling::*[1]/@WIDTH)}">
	<xsl:apply-templates select="current-group()" mode="block"/>
      </TextBlock>
    </xsl:for-each-group>
  </xsl:template>
  <xsl:template match="alto:TextBlock" mode="block">
    <xsl:apply-templates mode="block"/>
  </xsl:template>
</xsl:stylesheet>
