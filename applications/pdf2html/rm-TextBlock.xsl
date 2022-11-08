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
  
  <xsl:template match="alto:TextBlock">
    <xsl:param name="cText1" select="string-join(alto:TextLine[1]/alto:String/@CONTENT,' ')"/>
    <xsl:param name="cText2" select="string-join(alto:TextLine[2]/alto:String/@CONTENT,' ')"/>
    <xsl:choose>
      <xsl:when test="string-length($cText1) &gt; 10
		      and count(//alto:Page[count(alto:PrintSpace/alto:TextBlock[$cText1=string-join(alto:TextLine[1]/alto:String/@CONTENT,' ')]) &gt; 0]) &gt; 3">
	<header-footer><xsl:value-of select="$cText1"/></header-footer>
      </xsl:when>
      <xsl:when test="string-length($cText1) &gt; 10
		      and count(following-sibling::alto:TextBlock) = 0
		      and count(alto:TextLine) &lt; 5
		      and count(alto:TextLine/alto:String[last()][matches(@CONTENT,'https://doi.org')]) = 1">
	<header-footer><xsl:value-of select="$cText1"/></header-footer>
      </xsl:when>
      <xsl:when test="string-length($cText2) &gt; 10
		      and alto:TextLine[2] and
		      count(//alto:Page[count(alto:PrintSpace/alto:TextBlock[$cText2=string-join(alto:TextLine[2]/alto:String/@CONTENT,' ')]) &gt; 0]) &gt; 3">
	<header-footer><xsl:value-of select="$cText2"/></header-footer>
      </xsl:when>
      <xsl:when test="count(alto:TextLine[preceding-sibling::*[1][local-name(.)='TextLine']
		                           and number(@HPOS) &lt; number(preceding-sibling::*[1]/@HPOS)-100]) &gt; 0">
	<xsl:for-each-group select="*" group-starting-with="*[position() = 0
							    or number(@HPOS) &lt; number(preceding-sibling::*[1]/@HPOS)-10]">
	  <alto:TextBlock>
	    <xsl:apply-templates select="current-group()" />
	  </alto:TextBlock>
	</xsl:for-each-group>
 	<xsl:apply-templates/>
      </xsl:when>
      <xsl:when test="count(alto:TextLine) &gt; 9">
 	<xsl:apply-templates/>
      </xsl:when>
      <xsl:when test="count(alto:TextLine) &gt; 0
		      and matches(alto:TextLine[1]/alto:String[1]/@CONTENT,'^[a-z]{2}')">
 	<xsl:apply-templates/>
      </xsl:when>
      <xsl:when test="(number(alto:TextLine[1]/@HPOS) &lt;= number(alto:TextLine[2]/@HPOS)
		      and number(alto:TextLine[2]/@HPOS) &lt; number(alto:TextLine[3]/@HPOS))
		      or (number(alto:TextLine[1]/@HPOS) &lt;= number(alto:TextLine[2]/@HPOS)
		      and number(alto:TextLine[2]/@HPOS) &lt;= number(alto:TextLine[3]/@HPOS)
		      and number(alto:TextLine[3]/@HPOS) &lt; number(alto:TextLine[4]/@HPOS))
		      or (count(alto:TextLine) &gt; 1 and count(alto:TextLine) &lt; 4)
		      or (count(alto:TextLine) = 1 and count(alto:TextLine[1]/alto:String) &lt; 6
		      and count(preceding-sibling::*[1]/alto:TextLine[1]/alto:String) &lt; 6)
		      or (count(alto:TextLine) = 1 and count(alto:TextLine[1]/alto:String) = 1
		      and matches(alto:TextLine[1]/alto:String[1]/@CONTENT,'^(http|[a-z]+[.][a-z]+/)'))
		      or (count(alto:TextLine) = 1
		      and //alto:TextStyle[@ID=fnc:most-frequent(current()/alto:TextLine[1]/alto:String/@STYLEREFS)]/@FONTSTYLE='bold')
		      ">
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


  <xsl:template match="alto:TextLine">
    <xsl:copy>
      <xsl:copy-of select="@*" />
      <xsl:attribute name="data-alto-above-space">
	<xsl:choose>
	  <xsl:when test="preceding-sibling::alto:TextLine[1]">
	    <xsl:value-of select="(@VPOS) - ((preceding-sibling::alto:TextLine[1]/@VPOS)+(preceding-sibling::alto:TextLine[1]/@HEIGHT))" />
	  </xsl:when>
	  <xsl:otherwise>
	    <xsl:text>0</xsl:text>
	  </xsl:otherwise>
	</xsl:choose>
      </xsl:attribute>
      <xsl:apply-templates />
    </xsl:copy>
  </xsl:template>

  <xsl:function name="fnc:most-frequent">
    <xsl:param name="tag"/>
    <xsl:choose>
      <xsl:when test="$tag">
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
	<xsl:value-of select="$items//alto:item[@count=$max][1]" />
      </xsl:when>
      <xsl:otherwise>
	<xsl:text>???</xsl:text>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

</xsl:stylesheet>
