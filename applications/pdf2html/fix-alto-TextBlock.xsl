<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:alto="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		xmlns:fnc="http://www.xsweet.org/2022/ext"
		exclude-result-prefixes="#all">
  <xsl:output method="xml" indent="yes"/>
  <xsl:preserve-space elements="*"/>
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  <xsl:template match="alto:Page">
    <xsl:param name="pgW" select="@WIDTH" />
    <xsl:param name="tW" select="max(//alto:TextBlock/@WIDTH)" />
    <xsl:param name="htW" select="(($tW)*0.5)" />
    <xsl:param name="cTB" select="count(descendant::alto:TextBlock)" />
    <xsl:param name="chTB" select="count(descendant::alto:TextBlock[((@WIDTH) &lt; ($htW)) and ((@WIDTH) &gt; (($htW)*0.3))])" />
    <xsl:param name="cols">
      <xsl:choose>
	<xsl:when test="($chTB*2) &gt; ($cTB)">
	  <xsl:text>2</xsl:text>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:text>1</xsl:text>
	</xsl:otherwise>
      </xsl:choose>
    </xsl:param>
    <xsl:copy>
      <xsl:attribute name="page-width" select="$pgW" />
      <xsl:attribute name="text-width" select="$tW" />
      <xsl:attribute name="text-blocks" select="$cTB" />
      <xsl:attribute name="half-text-blocks" select="$chTB" />
      <xsl:attribute name="columns" select="$cols"/>
      <xsl:apply-templates>
	<xsl:with-param name="columns" select="$cols"/>
      </xsl:apply-templates>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="alto:PrintSpace">
    <xsl:param name="columns" />
    <xsl:copy>
      <xsl:choose>
	<xsl:when test="($columns) = 1">
	  <xsl:for-each-group select="alto:TextBlock" group-starting-with="*[count(alto:TextLine) &gt; 1
						            or ((@HPOS) &lt;  min(ancestor::alto:Page//alto:TextBlock/@HPOS)+50
								and 
							        (not(alto:TextLine[1][fnc:most-frequent(alto:String/@STYLEREFS) = fnc:most-frequent(../preceding-sibling::*[1]/alto:TextLine[1]/alto:String/@STYLEREFS)])
								or (((@WIDTH) &gt; ((preceding-sibling::*[1]/@WIDTH) + 50))
							                and not(matches(descendant::alto:String[1]/@CONTENT,'^[a-z]'))
							                and not(matches(preceding-sibling::*[1]/descendant::alto:String[last()]/@CONTENT,'^(and|or|of|to|from|the|is|was|were)$')))
								or //alto:Styles/alto:TextStyle[@ID=current()/alto:TextLine[1]/alto:String[1]/@STYLEREFS]/@FONTSTYLE='superscript'))
								or (count(preceding-sibling::*[1]/alto:TextLine/alto:String) &lt; 8
								   and (@HPOS) &lt; (preceding-sibling::alto:TextBlock[1]/@HPOS)+10
								   and matches(alto:TextLine[1]/alto:String[1]/@CONTENT,'^[0-9]+[.]'))
									   ]">
	    <TextBlock HPOS="{current-group()[1]/@HPOS}" WIDTH="{current-group()[1]/@WIDTH}" pHPOS="{(preceding-sibling::*[1]/@HPOS) + (preceding-sibling::*[1]/@WIDTH)}" cSTYLEREFS="{current-group()[1]/alto:TextLine[1]/alto:String[1]/@STYLEREFS}" pSTYLEREFS="{current-group()[1]/preceding-sibling::*[1]/alto:TextLine[1]/alto:String[1]/@STYLEREFS}" mFreq="{fnc:most-frequent(current-group()[1]/alto:TextLine[1]/alto:String/@STYLEREFS)}" minHPOS="{min(ancestor::alto:Page//alto:TextBlock/@HPOS)}">
	      <xsl:apply-templates select="current-group()" />
	    </TextBlock>
	  </xsl:for-each-group>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:apply-templates />
	</xsl:otherwise>
      </xsl:choose>
    </xsl:copy>
  </xsl:template>
  
  <xsl:template match="alto:TextBlockx">
    <xsl:for-each select="alto:TextLine">
      <xsl:sort select="@HPOS" data-type="number" order="ascending"/>
      <xsl:copy>
	<xsl:apply-templates />
      </xsl:copy>
    </xsl:for-each>
  </xsl:template>
  <xsl:template match="alto:TextBlock">
    <xsl:apply-templates />
  </xsl:template>  
  <xsl:function name="fnc:most-frequent">
    <xsl:param name="tag"/>
    <xsl:variable name="items">
      <items>
	<xsl:for-each select="distinct-values($tag)">
	  <xsl:variable name="this" select="."/>
	  <item count="{count($tag[.=$this])}">
	    <xsl:value-of select="."/>
	  </item>
	</xsl:for-each>
      </items>
    </xsl:variable>
    <xsl:variable name="max" select="max($items//alto:item/@count)"/>
    <xsl:value-of select="$items//alto:item[@count=$max]" />
  </xsl:function>
</xsl:stylesheet>
