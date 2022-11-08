<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="3.0"
		xmlns:alto="http://www.loc.gov/standards/alto/ns-v3#"
		xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
		xmlns:xs="http://www.w3.org/2001/XMLSchema"
		xmlns:xsw="http://coko.foundation/xsweet"
		xmlns:functx="http://www.functx.com"
		exclude-result-prefixes="#all">
  <xsl:param name="pagestyle" select="'border: solid thin black; margin: 2em;'"/>
  <xsl:param name="superstyle" select="'vertical-align:baseline; position:relative; top:-0.4em;'"/>
  <xsl:param name="substyle" select="'vertical-align:baseline; position:relative; top:0.4em;'"/>
  <xsl:output method="xhtml" indent="yes"/>
  <xsl:preserve-space elements="*" />
  <xsl:template match="/">
    <html>
      <head>
	<meta charset="UTF-8" />
	<xsl:apply-templates select="//alto:Styles"/>
	<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css"  />
      </head>
      <body>
	<xsl:apply-templates select="//alto:Page"/>
      </body>
    </html>
  </xsl:template>
  <xsl:template match="alto:Styles">
    <style>
      td {
         border: thin solid black;	   
      }
      img {
         background-color: lightgrey;
         border: thin solid black;
	 max-width: 70%;
      }
      [data-alto-name=footer] {
          display: none;
      }
      [data-alto-name=header] {
          display: none;
      }
      [data-alto-mode=math] {
         background-color: aqua;
         border: thin solid black;
	 max-width: 70%;
      }
      [data-alto-name=Page] {
          <xsl:value-of select="$pagestyle" />
      }
      div::after {
         content: "\00B6"
      }
      <xsl:apply-templates />
    </style>
  </xsl:template>
  <xsl:template match="alto:TextStyle">
    .<xsl:value-of select="@ID"/> {
    <xsl:if test="@FONTTYPE">
      font-family: <xsl:apply-templates select="@FONTTYPE"/>;
    </xsl:if>
    <xsl:if test="@FONTSIZE">
      font-size: <xsl:apply-templates select="@FONTSIZE"/>;
    </xsl:if>
    <xsl:if test="@FONTSTYLE='italics' or @FONTSTYLE='bold italics'">
      font-style: italic;
    </xsl:if>
    <xsl:if test="@FONTSTYLE='bold' or @FONTSTYLE='bold italics'">
      font-weight: bold;
    </xsl:if>
    <xsl:if test="@FONTSTYLE='superscript'">
      <xsl:value-of select="$superstyle"/>
    </xsl:if>
    <xsl:if test="@FONTSTYLE='subscript'">
      <xsl:value-of select="$substyle"/>
    </xsl:if>
    <xsl:if test="matches(@FONTCOLOR,'^[f]+$')">
      color: white;
    </xsl:if>
    }
  </xsl:template>
  <xsl:template match="alto:Page">
    <!--TODO: Page-breaks yet to be handled-->
    <div data-alto-name="{local-name(.)}" data-alto-maxwidth="{max(descendant::alto:TextLine/@WIDTH)}" page-width="{@page-width}" text-width="{@text-width}" columns="{@columns}">
      <xsl:apply-templates />
      <br class='page-break'/>
    </div>
  </xsl:template>
  
  <xsl:template match="alto:TextBlock">
    <xsl:param name="pHPOS" select="number(preceding-sibling::*[self::alto:TextBlock or self::alto:TextLine][1]/@HPOS) + number(preceding-sibling::*[self::alto:TextBlock or self::alto:TextLine][1]/@WIDTH)"/>
    <xsl:param name="words" select="'^(the|is|of|for|was|from|to|and|that|where|as|can|could|may|also|be)$'" />
    <xsl:param name="operators" select="'[=+∈]'" />
    <xsl:choose>
      <xsl:when test="count(alto:TextLine/alto:String[matches(@CONTENT,$words)]) &lt; 1
		      and (count(alto:TextLine/alto:String[
		                                           count(preceding-sibling::alto:String[matches(@CONTENT,'http')]) &lt; 1 
		                                           and not(matches(@CONTENT,'http'))
							   and matches(@CONTENT,$operators)]) &gt; 0
		           or count(alto:TextLine/alto:String[matches(@CONTENT,'^[^0-9,.*∗-]$')]) &gt; 3
			   or (count(alto:TextLine/alto:String) &gt; 2
			        and count(alto:TextLine/alto:String[string-length(@CONTENT) &gt; 1]) = 0)
			  )">
	<div data-alto-mode="math">
	  <xsl:if test="preceding-sibling::*[1]/@HPOS">
	    <xsl:attribute name="pHPOS" select="$pHPOS" />
	  </xsl:if>
	  <xsl:if test="@HPOS">
	    <xsl:attribute name="HPOS" select="@HPOS" />
	  </xsl:if>
	  <xsl:if test="@WIDTH">
	    <xsl:attribute name="WIDTH" select="@WIDTH" />
	  </xsl:if>
	  <xsl:apply-templates>
	    <xsl:with-param name="alto-info" select="'table'" />
	  </xsl:apply-templates>
	</div>
      </xsl:when>
      <!--complicated beast of a code follows that need to be tamed or converted or let it grow wild into machine-learning-->
      <xsl:when test="(count(alto:TextLine[count(alto:String[not(matches(@CONTENT,'^([0-9]*[.])?[0-9]+$'))]) &gt; 7]) &lt; 1
		      and 
                      ((count(alto:TextLine) &gt; 1 and count(alto:TextLine) &lt; 8
		         and count(alto:TextLine[number(@data-alto-above-space) &lt; 0]) &gt; 0)
		      or (count(alto:TextLine) &gt; 2
	                and (number(alto:TextLine[1]/alto:String[last()]/@HPOS) &lt; number(alto:TextLine[2]/@HPOS))
		        and (number(alto:TextLine[2]/alto:String[last()]/@HPOS) &lt; number(alto:TextLine[3]/@HPOS)))
		      or (count(alto:TextLine) = 2
		          and (number(alto:TextLine[1]/alto:String[last()]/@HPOS) &lt; number(alto:TextLine[2]/@HPOS)))
		      or (count(alto:TextLine) &gt; 2
	                and (number(alto:TextLine[1]/@HPOS) &lt;= number(alto:TextLine[2]/@HPOS))
		        and (number(alto:TextLine[2]/alto:String[last()]/@HPOS) &lt; number(alto:TextLine[3]/@HPOS)))
		      or (count(alto:TextLine) &gt; 3
	                and (number(alto:TextLine[1]/@HPOS) = number(alto:TextLine[2]/@HPOS))
	                and (number(alto:TextLine[2]/@HPOS) &lt;= number(alto:TextLine[3]/@HPOS))
		        and (number(alto:TextLine[3]/alto:String[last()]/@HPOS) &lt; number(alto:TextLine[4]/@HPOS)))
		      or (count(alto:TextLine) = 1
		          and count(alto:TextLine[1]/alto:String[matches(@CONTENT,'^([0-9]*[.])?[0-9]+$')]) &gt; 2)
		      ))">
	<tr class="functx:most-frequent(alto:TextLine/alto:String/@STYLEREFS)">
	  <xsl:if test="preceding-sibling::*[1]/@HPOS">
	    <xsl:attribute name="pHPOS" select="$pHPOS" />
	  </xsl:if>
	  <xsl:if test="@HPOS">
	    <xsl:attribute name="HPOS" select="@HPOS" />
	  </xsl:if>
	  <xsl:if test="@WIDTH">
	    <xsl:attribute name="WIDTH" select="@WIDTH" />
	  </xsl:if>
	  <xsl:apply-templates>
	    <xsl:with-param name="alto-info" select="'table'" />
	  </xsl:apply-templates>
	</tr>
      </xsl:when>
      <xsl:otherwise>
	<div data-alto-name="{local-name(.)}" class="{descendant::alto:String[position()=last()]/@STYLEREFS}" att1="{alto:TextLine[1]/@HPOS}"  att2="{alto:TextLine[2]/@HPOS}"  att3="{alto:TextLine[3]/@HPOS}" cnt="{count(alto:TextLine)}" flag1="{(count(alto:TextLine) &gt; 2)}" flag2="{(number(alto:TextLine[1]/@HPOS) &lt; number(alto:TextLine[2]/@HPOS))}" flag3="{(number(alto:TextLine[2]/@HPOS) &lt; number(alto:TextLine[3]/@HPOS))}" flag="{(count(alto:TextLine) &gt; 2)
		      and (number(alto:TextLine[1]/@HPOS) &lt; number(alto:TextLine[2]/@HPOS))
		      and (number(alto:TextLine[2]/@HPOS) &lt; number(alto:TextLine[3]/@HPOS))}">
	  <xsl:if test="count(alto:TextLine) &gt; 1">
	    <xsl:attribute name="line-height" select="(alto:TextLine[2]/@VPOS) - (alto:TextLine[1]/@VPOS)"/>
	  </xsl:if>
	  <xsl:apply-templates />
	</div>
      </xsl:otherwise>
    </xsl:choose>	
  </xsl:template>

  <xsl:template match="alto:TextBlock[(@HEIGHT*1.0) &gt; (@WIDTH*1.0)
                                      and (@WIDTH*1.0) &lt; 20]">
    <!--div data-alto-name="{local-name(.)}" class="{descendant::alto:String[position()=last()]/@STYLEREFS}" text-align="vertical">
      <xsl:apply-templates />
    </div-->
  </xsl:template>

  <xsl:template match="alto:TextLine">
    <xsl:param name="alto-info" />
    <xsl:param name="HPOS" select="number(@HPOS)"/>
    <xsl:param name="pHPOS" select="number(preceding-sibling::*[1]/@HPOS)"/>
    <xsl:choose>
      <xsl:when test="$alto-info='table'">
	<!--Depending on relative HPOS values table cells must be decided-->
	<td>
	  <xsl:if test="@STYLEREFS">
	    <xsl:attribute name="class">
	      <xsl:value-of select="@STYLEREFS"/>
	    </xsl:attribute>
	  </xsl:if>
	  <xsl:if test="preceding-sibling::*[1]/@HPOS">
	    <xsl:attribute name="pHPOS" select="$pHPOS" />
	  </xsl:if>
	  <xsl:if test="@HPOS">
	    <xsl:attribute name="HPOS" select="@HPOS" />
	  </xsl:if>
	  <xsl:if test="@WIDTH">
	    <xsl:attribute name="WIDTH" select="@WIDTH" />
	  </xsl:if>
	  <xsl:apply-templates>
	    <xsl:with-param name="alto-info" select="'table'" />
	  </xsl:apply-templates>
	  <xsl:if test="not(matches(alto:String[last()]/@CONTENT,'(-|­)$'))">
	    <span data-alto-name="line-break" last="{alto:String[last()]/@CONTENT}"><xsl:text>&#x20;</xsl:text></span>
	  </xsl:if>
	</td>
      </xsl:when>
      <xsl:when test="@data-rm-class='line-number'"/>
      <xsl:otherwise>
	<span data-alto-name="{local-name(.)}">
	  <xsl:apply-templates />
	  <!--Handling line-breaks here-->
	  <xsl:choose>
	    <xsl:when test="matches(alto:String[last()]/@CONTENT,'^doi:.{5,}$')">
	      <!--br/-->
	    </xsl:when>
	    <!--xsl:when test="local-name(preceding-sibling::*[1])='TextLine'
                            and (preceding-sibling::*[1]/@WIDTH)-(@WIDTH) &gt; 100">
	      <br/>
	    </xsl:when-->
	    <xsl:when test="not(matches(alto:String[last()]/@CONTENT,'(-|­)$'))">
	      <span data-alto-name="line-break" last="{alto:String[last()]/@CONTENT}"><xsl:text>&#x20;</xsl:text></span>
	    </xsl:when>
	    <xsl:otherwise/>
	  </xsl:choose>
	</span>
      </xsl:otherwise>
    </xsl:choose>

  </xsl:template>

  <xsl:template match="alto:String">
    <xsl:param name="content">
      <xsl:choose>
	<xsl:when test="local-name(following-sibling::*[1])='String'">
	  <xsl:value-of select="concat(@CONTENT,' ')" />
	</xsl:when>
	<xsl:otherwise>
	  <xsl:value-of select="@CONTENT" />
	</xsl:otherwise>
      </xsl:choose>
    </xsl:param>
    <xsl:param name="styleId" select="@STYLEREFS" />
    <xsl:param name="styletag" select="//alto:TextStyle[@ID=$styleId]" />
    <xsl:param name="family" select="$styletag/@FONTFAMILY" />
    <xsl:param name="style" select="$styletag/@FONTSTYLE" />
    <xsl:param name="size" select="$styletag/@FONTSIZE" />
    <xsl:param name="familystyle">
      <xsl:choose>
	<xsl:when test="matches($family,'medi(um)?$')">
	  <xsl:text>bold</xsl:text>
	</xsl:when>
	<xsl:when test="matches($family,'(ital(ics)?|cmmi[0-9]+)$')">
	  <xsl:text>italic</xsl:text>
	</xsl:when>
	<xsl:when test="matches($family,'(bold|cmbx[0-9]+)$')">
	  <xsl:text>bold</xsl:text>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:text>none</xsl:text>
	</xsl:otherwise>
      </xsl:choose>
    </xsl:param>
    <span data-alto-name="{local-name(.)}">
      <xsl:if test="@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:if test="$style">
	<xsl:attribute name="font-style">
	  <xsl:value-of select="$style"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:if test="$familystyle">
	<xsl:attribute name="family-style">
	  <xsl:value-of select="$familystyle"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:if test="$family">
	<xsl:attribute name="font-family">
	  <xsl:value-of select="$family"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:if test="$size">
	<xsl:attribute name="font-size">
	  <xsl:value-of select="$size"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:choose>
	<xsl:when test="position()=last()
			and matches($content,'(-|­)$')
			and not(//alto:String[count(following-sibling::alto:String) &gt; 0
			                      and matches(@CONTENT,functx:escape-for-regex(replace($content,'­','-')))])">
	  <xsl:value-of select="replace($content,'(-|­)$','')"/>
	</xsl:when>
	<xsl:otherwise>
	  <xsl:value-of select="$content"/>
	</xsl:otherwise>
      </xsl:choose>
    </span>
  </xsl:template>
  <xsl:template match="alto:SP[@WIDTH &gt; 0.1]">
    <xsl:param name="alto-info" />
    <span data-alto-name="{local-name(.)}">
      <xsl:if test="preceding-sibling::alto:String[1]/@STYLEREFS">
	<xsl:attribute name="class">
	  <xsl:value-of select="preceding-sibling::alto:String[1]/@STYLEREFS"/>
	</xsl:attribute>
      </xsl:if>
      <xsl:text>&#x20;</xsl:text>
      <xsl:if test="$alto-info='table'
                    and @WIDTH &gt; 5">
	<xsl:text>&#x20;</xsl:text>
      </xsl:if>
    </span>
  </xsl:template>
  <xsl:template match="alto:PrintSpace/alto:Illustration[@TYPE='svg']" />
  <xsl:template match="alto:Illustration[@TYPE='image']">
    <div data-alto-name="{local-name(.)}">
      <xsl:if test="//alto:String[100]/@STYLEREF">
	<xsl:attribute name="class">
	  <xsl:value-of select="//alto:String[100]/@STYLEREF"/>
	</xsl:attribute>
      </xsl:if>      
      <img data-alto-name="{local-name(.)}" alt="XXXXX" title="image">
	<xsl:if test="@FILEID">
	  <xsl:attribute name="src">
	    <xsl:value-of select="@FILEID"/>
	  </xsl:attribute>
	</xsl:if>      
	<xsl:if test="@WIDTH">
	  <xsl:attribute name="width">
	    <xsl:value-of select="@WIDTH"/>
	  </xsl:attribute>
	</xsl:if>      
	<xsl:if test="@HEIGHT">
	  <xsl:attribute name="height">
	    <xsl:value-of select="@HEIGHT"/>
	  </xsl:attribute>
	</xsl:if>      
      </img>
    </div>
  </xsl:template>

  <xsl:template match="alto:header-footer" />
  
  <xsl:function name="functx:escape-for-regex" as="xs:string">
    <xsl:param name="arg" as="xs:string?"/>
    <xsl:sequence
        select=" 
		replace($arg,
		'(\.|\[|\]|\\|\||\-|\^|\$|\?|\*|\+|\{|\}|\(|\))','\\$1')
		"
        />
  </xsl:function>
  <xsl:function name="functx:most-frequent">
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
