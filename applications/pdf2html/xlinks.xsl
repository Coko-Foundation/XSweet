<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:fn="http://www.w3.org/2005/xpath-functions"
		xmlns:xsw="http://coko.foundation/xsweet"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml" />
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>
  <xsl:param name="author-pattern" as="xs:string">(\p{Lu}[\p{L}-]+)( et al.)?, ([0-9]{4})</xsl:param>

  <!--xsl:mode on-no-match="shallow-copy"/-->

  <xsl:template match="text()" priority="10">
    <xsl:analyze-string select="." regex="Section\s(\d+)|Figure\s(\d+)|Table\s(\d+)|Equation\s(\d+)|\[(\d+)\]">
      <xsl:matching-substring>
	<xsl:choose>
	  <xsl:when test="matches(.,'Section\s(\d+)')" >
	    <a href="#sec{regex-group(1)}">
	      <xsl:value-of select="."/>     
	    </a>
	  </xsl:when>
	  <xsl:when test="matches(.,'Figure\s(\d+)')" >
	    <a href="#fig{regex-group(2)}">
	      <xsl:value-of select="."/>     
	    </a>       
	  </xsl:when>
	  <xsl:when test="matches(.,'Table\s(\d+)')" >
	    <a href="#tbl{regex-group(3)}">
	      <xsl:value-of select="."/>     
	    </a>       
	  </xsl:when>
	  <xsl:when test="matches(.,'Equation\s(\d+)')" >
	    <a href="#eq{regex-group(4)}">
	      <xsl:value-of select="."/>     
	    </a>       
	  </xsl:when>
	  <xsl:when test="matches(.,'\[(\d+)\]')" >
	    <a href="#bib{regex-group(5)}">
	      <xsl:value-of select="."/>     
	    </a>       
	  </xsl:when>
	  <xsl:otherwise>
	    <xsl:value-of select="."/>
	  </xsl:otherwise>
	</xsl:choose>
      </xsl:matching-substring>
      <xsl:non-matching-substring>
	<xsl:apply-templates select="analyze-string(., $author-pattern)" mode="wrap-authors"/>
      </xsl:non-matching-substring>
    </xsl:analyze-string>
  </xsl:template>
  
  <xsl:template match="fn:match" mode="wraping-authors">
    <a href="#bib{fn:group[@nr = 1]}{fn:group[@nr = 3]}">
      <xsl:apply-templates mode="#current"/>
    </a>
  </xsl:template>

  <xsl:template match="span[ancestor::div[1]/preceding-sibling::*[matches(.,'^References')]
		       and matches(.,'^[0-9]+[.]?$')]">
    <xsl:variable name="bib" select="replace(.,'^([0-9]+)[.]?$','$1')" />
    <a name="bib{$bib}">
      <xsl:apply-templates />
    </a>
  </xsl:template>
  <!--
      <xsl:template match="span[matches(.,'^\[[0-9]+\]')]">
      <xsl:variable name="bib" select="replace(.,'^\[([0-9]+)\].*$','$1')" />
      <a href="#bib{$bib}">
      <xsl:apply-templates />
      </a>
      </xsl:template>
      <xsl:template match="span[matches(.,'^\p{Lu}\p{Ll}+,?$')
      and following-sibling::*[1][.=' ']
      and following-sibling::*[2][matches(.,'^(\(?(18|19|20|21)([0-9]{2})\)?|et)$')]
      and not(ancestor::div[1]/preceding-sibling::*[matches(.,'^References')])
      ]">
      <xsl:variable name="name" select="replace(.,',$','')" />
      <xsl:variable name="date" select="replace(following-sibling::*[2],'^\(?(18|19|20|21)([0-9]{2})\)?$','$1$2')" />
      <a href="#bib{$name}{$date}">
      <xsl:apply-templates />
      </a>
      </xsl:template>
  -->

</xsl:stylesheet>
