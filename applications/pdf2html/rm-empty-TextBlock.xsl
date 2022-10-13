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
      <xsl:when test="number(alto:TextLine[1]/@HPOS) &lt; number(alto:TextLine[2]/@HPOS)
		      and number(alto:TextLine[2]/@HPOS) &lt; number(alto:TextLine[3]/@HPOS)">
	<xsl:for-each-group select="*" group-starting-with="*[number(@HPOS) &lt; number(preceding-sibling::alto:TextLine[1]/@HPOS)]">
	  <TextBlock HPOS="{current()/@HPOS}" WIDTH="{current()/@WIDTH}">
	    <xsl:apply-templates select="current-group()"/>
	  </TextBlock>
	</xsl:for-each-group>
      </xsl:when>
      <!--need to look at if HPOS of TextLine(s) is fnc:montonic or not--> 
      <xsl:when test="count(alto:TextLine) &lt; 6">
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

  <xsl:function name="fnc:monotone">
    <xsl:param name="tag"/>
    <xsl:variable name="flag">
      <xsl:for-each select="$tag">
	<xsl:variable name="p" select="position()" />
	<xsl:if test="not(number(.) =$tag[$p+1])">
	  <xsl:text>true</xsl:text>
	</xsl:if>
      </xsl:for-each>
    </xsl:variable>
    <xsl:value-of select="matches($flag,'')" />
  </xsl:function>

</xsl:stylesheet>
