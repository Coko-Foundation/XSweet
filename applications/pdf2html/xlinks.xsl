<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:fn="http://www.w3.org/2005/xpath-functions"
		xmlns:xsw="http://coko.foundation/xsweet"
		xmlns:fnc="http://www.xsweet.org/2022/ext"
		exclude-result-prefixes="#all">
  <xsl:output method="xhtml" />
  <xsl:template match="/|node()|*|@*">
    <xsl:copy>
      <xsl:apply-templates select="node()|*|@*" />
    </xsl:copy>
  </xsl:template>

  <xsl:param name="para-rgxp">
    <text-patterns>
      <sec>Section\s(\d+)</sec>
      <fig>Figure\s(\d+)</fig>
      <tbl>Table\s(\d+)</tbl>
      <eqn>Equation\s(\d+)</eqn>
      <bib>\[(\d[\d, -]*)\]</bib>
      <name-date-direct>([A-Z][a-z-]+(?:\s+et al[.])?\s+\((?:17|18|19|20|21)[0-9][0-9]\))</name-date-direct>
      <name-date-implicit>([A-Z][a-z-]+(?:\s+et al[.])?,\s+(?:17|18|19|20|21)[0-9][0-9])</name-date-implicit>
      <www>http://(.*)</www>
    </text-patterns>
  </xsl:param>
  <xsl:param name="bib-rgxp">
    <text-patterns>
      <brkno>^(?:\[)?([0-9]+[a-z]?)(?:\]|[.])?\s+</brkno>
      <doi>doi:(.*)</doi>
      <www>http://(.*)</www>
      <brkunno>(\p{Lu}[\p{L}-]+)(.*)\s+\(([0-9]{4})\)</brkunno>
    </text-patterns>
  </xsl:param>
  <xsl:template match="div[not(preceding-sibling::*[matches(.,'^References')])]/text()" priority="10">
    <xsl:analyze-string select="." regex="{string-join($para-rgxp/text-patterns/*,'|')}">
      <xsl:matching-substring>
	<xsl:choose>
	  <xsl:when test="matches(.,$para-rgxp/text-patterns/sec)" >
	    <a href="#sec{regex-group(1)}">
	      <xsl:value-of select="."/>     
	    </a>
	  </xsl:when>
	  <xsl:when test="matches(.,$para-rgxp/text-patterns/fig)" >
	    <a href="#fig{regex-group(2)}">
	      <xsl:value-of select="."/>     
	    </a>
	  </xsl:when>
	  <xsl:when test="matches(.,$para-rgxp/text-patterns/tbl)" >
	    <a href="#tbl{regex-group(3)}">
	      <xsl:value-of select="."/>     
	    </a>       
	  </xsl:when>
	  <xsl:when test="matches(.,$para-rgxp/text-patterns/eqn)" >
	    <a href="#eqn{regex-group(4)}">
	      <xsl:value-of select="."/>     
	    </a>
	  </xsl:when>
	  <xsl:when test="matches(.,$para-rgxp/text-patterns/bib)" >
	    <xsl:text>[</xsl:text>
	    <xsl:copy-of select="fnc:get-anchors(regex-group(5),'#bib')"/>
	    <xsl:text>]</xsl:text>
	  </xsl:when>
	  <xsl:when test="matches(.,$para-rgxp/text-patterns/name-date-direct)" >	    
	    <a>
	      <xsl:attribute name="href">
		<xsl:text>#bib</xsl:text>
		<xsl:value-of select="replace(replace(regex-group(6),'[^A-Za-z0-9]',''),'etal','')"/>
	      </xsl:attribute>
	      <xsl:value-of select="."/>
	    </a>
	  </xsl:when>
	  <xsl:when test="matches(.,$para-rgxp/text-patterns/name-date-implicit)"> 
	    <a>
	      <xsl:attribute name="href">
		<xsl:text>#bib</xsl:text>
		<xsl:value-of select="replace(replace(regex-group(7),'[^A-Za-z0-9]',''),'etal','')"/>
	      </xsl:attribute>
	      <xsl:value-of select="."/>
	    </a>
	  </xsl:when>
	  <xsl:when test="matches(.,$para-rgxp/text-patterns/www)" >
	    <a href="http://{regex-group(9)}">
	      <xsl:value-of select="."/>
	    </a>
	  </xsl:when>
	  <xsl:otherwise>
	    <xsl:value-of select="."/>
	  </xsl:otherwise>
	</xsl:choose>
      </xsl:matching-substring>
      <xsl:non-matching-substring>
	<xsl:value-of select="."/>
      </xsl:non-matching-substring>
    </xsl:analyze-string>
  </xsl:template>

  <xsl:template match="div[preceding-sibling::*[matches(.,'^References')]]/b[position() = 1]/text()[matches(.,'^(?:\[)?([0-9]+)[.]?(?:\])?$')]" priority="100">
    <xsl:param name="no" select="replace(.,'^(?:\[)?([0-9]+)[.]?(?:\])?$','$1')"/>
    <a name="bib{$no}">
      <xsl:value-of select="."/>
    </a>
  </xsl:template>
  <xsl:template match="div[preceding-sibling::*[matches(.,'^References')]
		       and matches(.,string-join($bib-rgxp/text-patterns/*,'|'))
		       ]/text()" priority="10">
    <xsl:analyze-string select="." regex="{string-join($bib-rgxp/text-patterns/*,'|')}">
      <xsl:matching-substring>
	<xsl:choose>
	  <xsl:when test="matches(.,$bib-rgxp/text-patterns/brkno)" >
	    <a name="bib{regex-group(1)}">
	      <xsl:value-of select="."/>     
	    </a>
	  </xsl:when>
	  <xsl:when test="matches(.,$bib-rgxp/text-patterns/brkunno)" >
	    <a name="bib{regex-group(4)}{regex-group(6)}">
	      <xsl:value-of select="."/>     
	    </a>
	  </xsl:when>
	  <xsl:when test="matches(.,$bib-rgxp/text-patterns/doi)" >
	    <a href="http://doi.org/{regex-group(2)}">
	      <xsl:value-of select="."/>     
	    </a>
	  </xsl:when>
	  <xsl:when test="matches(.,$bib-rgxp/text-patterns/www)" >
	    <a href="http:{regex-group(3)}">
	      <xsl:value-of select="."/>     
	    </a>
	  </xsl:when>
	  <xsl:otherwise>
	    <xsl:value-of select="."/>
	  </xsl:otherwise>
	</xsl:choose>
      </xsl:matching-substring>
      <xsl:non-matching-substring>
	<xsl:value-of select="."/>
      </xsl:non-matching-substring>
    </xsl:analyze-string>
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
  <xsl:function name="fnc:get-anchors">
    <xsl:param name="text" />
    <xsl:param name="prefix" />
    <span class="xref">
      <xsl:for-each select="tokenize(normalize-space($text), ',\s*')">
        <a>
	  <xsl:attribute name="href">
	    <xsl:value-of select="fnc:get-xids(.,$prefix)"/>
	  </xsl:attribute>
	  <xsl:value-of select="."/>
	</a>
	<xsl:if test="position() != last()">, </xsl:if>
      </xsl:for-each>
    </span>
  </xsl:function>

  <xsl:function name="fnc:get-xids">
    <xsl:param name="text" />
    <xsl:param name="prefix" />
    <xsl:choose>
      <xsl:when test="count(tokenize(normalize-space($text),'[-]')) &gt; 1">
	<xsl:for-each select="xs:integer(tokenize(normalize-space($text),'[-]')[0]) to xs:integer(tokenize(normalize-space($text),'[-]')[1])">
	  <xsl:value-of select="$prefix"/>
	  <xsl:value-of select="."/>
	  <xsl:if test="position() != last()">
	    <xsl:text> </xsl:text>
	  </xsl:if>
	</xsl:for-each>
      </xsl:when>
      <xsl:otherwise>
	<xsl:value-of select="$prefix"/>
	<xsl:value-of select="$text"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:function>

</xsl:stylesheet>
