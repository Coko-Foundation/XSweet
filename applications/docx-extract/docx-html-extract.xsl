<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
  xmlns:rel="http://schemas.openxmlformats.org/package/2006/relationships"

  xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"

  xmlns="http://www.w3.org/1999/xhtml" xmlns:xsw="http://coko.foundation/xsweet"
  exclude-result-prefixes="#all">

<!-- For docs on WordML, see (at least):

  http://webapp.docx4java.org/OnlineDemo/ecma376/WordML/index.html

  -->


  <!-- Indent should really be no, but for testing. -->
  <xsl:output method="xml" indent="no" omit-xml-declaration="yes"/>

  <xsl:variable name="endnotes-file"  select="resolve-uri('endnotes.xml',  document-uri(/))"/>
  <xsl:variable name="footnotes-file" select="resolve-uri('footnotes.xml', document-uri(/))"/>
  <xsl:variable name="styles-file"    select="resolve-uri('styles.xml',    document-uri(/))"/>
  <xsl:variable name="rels-file"      select="resolve-uri('_rels/document.xml.rels',    document-uri(/))"/>
  <!-- We have no interest in stylesWithEffects.xml. -->

  <!--<xsl:variable name="endnotes-file" select="'x'"/>
  <xsl:variable name="styles-file"   select="'x'"/>-->

  <xsl:variable name="endnotes-doc">
    <xsl:if test="doc-available($endnotes-file)">
      <xsl:sequence select="doc($endnotes-file)"/>
    </xsl:if>
  </xsl:variable>

  <xsl:variable name="footnotes-doc">
    <xsl:if test="doc-available($footnotes-file)">
      <xsl:sequence select="doc($footnotes-file)"/>
    </xsl:if>
  </xsl:variable>

  <!-- If no styles are found we get a root (temporary tree) w/ no branches. -->
  <xsl:variable name="styles">
    <xsl:if test="doc-available($styles-file)">
      <xsl:sequence select="doc($styles-file)"/>
    </xsl:if>
  </xsl:variable>

  <xsl:variable name="relations-doc">
    <xsl:if test="doc-available($rels-file)">
      <xsl:sequence select="doc($rels-file)"/>
    </xsl:if>
  </xsl:variable>


  <xsl:key name="styles-by-id" match="w:style" use="@w:styleId"/>

  <xsl:key name="rels-by-id"   match="rel:Relationship"  use="@Id"/>

  <!-- Reinstate footnotes handling when we have some. -->
  <!-- <xsl:variable name="footnotes-doc" select="document('footnotes.xml',/)"/>
       <xsl:key name="footnotes-by-id" match="w:footnote" use="@w:id"/> -->



 <!-- Run on 'document.xml' inside a .docx -->

  <!-- Note that unprefixed elements are in namespace http://www.w3.org/1999/xhtml -->
  <xsl:template match="/w:document">
    <html>
      <head>
        <meta charset="UTF-8"/>
        <style type="text/css">
          <!-- Retrieving and writing only those styles actually used.
               The key retrieves w:style elements in the styles.xml document. -->
          <xsl:apply-templates select="//(w:pStyle|w:rStyle)/key('styles-by-id',@w:val, $styles)"/>
        </style>
      </head>
      <xsl:apply-templates select="w:body"/>
    </html>
  </xsl:template>

  <!-- DrawingML - we traverse in case there's content buried therein, but we do not pursue. -->
  <xsl:template match="wp:*" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing">
    <!-- Nor do we pick up text unless we kick back into the w: namespace. -->
    <xsl:apply-templates select="*"/>
  </xsl:template>

  <xsl:template match="w:body">
    <body>
      <div class="docx-body">
        <xsl:apply-templates select="w:p | w:tbl"/>
      </div>
      <div class="docx-endnotes">
        <xsl:apply-templates select="$endnotes-doc/*/w:endnote"/>
      </div>
      <div class="docx-footnotes">
        <xsl:apply-templates select="$footnotes-doc/*/w:footnote"/>
      </div>
    </body>
  </xsl:template>

  <xsl:template match="w:drawing">
    <div class="drawing">
      <xsl:apply-templates/>
    </div>
  </xsl:template>

  <xsl:template match="w:endnote">
    <div class="docx-endnote" id="en{@w:id}">
      <xsl:apply-templates select="w:p"/>
    </div>
  </xsl:template>

  <xsl:template match="w:endnoteRef | w:footnoteRef">
    <span class="{local-name()}">
      <xsl:comment> value to be generated </xsl:comment>
    </span>
  </xsl:template>

  <xsl:template match="w:footnote">
    <div class="docx-footnote" id="fn{@w:id}">
      <xsl:apply-templates select="w:p"/>
    </div>
  </xsl:template>


  <!-- //w:p/w:pPr/w:pStyle -->
  <xsl:function name="xsw:safeClass" as="xs:string">
    <xsl:param name="val" as="attribute()"/>
    <xsl:variable name="safer" select="replace($val, '[\.:\C]', '')"/>
    <xsl:value-of>
      <!-- Drop in a _ if the first character is not an initial name char in XML (or HTML NMTOKEN) -->
      <xsl:if test="matches($safer, '^\I')">_</xsl:if>
      <xsl:value-of select="$safer"/>
    </xsl:value-of>
  </xsl:function>

  <xsl:variable name="debug" select="false()"/>


  <xsl:key name="internal-refs" match="w:hyperlink[exists(@w:anchor)]" use="@w:anchor"/>

  <xsl:template match="w:bookmarkStart">
    <a>
      <xsl:apply-templates select="@w:name"/>
        <xsl:attribute name="id">
          <xsl:text>docx-bookmark_</xsl:text>
          <xsl:value-of select="@w:id"/>
        </xsl:attribute>
      <xsl:comment> bookmark <xsl:for-each select="@w:name">='<xsl:value-of select="."/>'</xsl:for-each> </xsl:comment>
    </a>
  </xsl:template>

  <xsl:template match="w:bookmarkStart/@w:name | w:bookmarkEnd/@w:name">
    <xsl:attribute name="class">
      <xsl:value-of select="local-name(..)"/>
    </xsl:attribute>
  </xsl:template>

  <xsl:template match="w:bookmarkEnd">
    <a>
        <xsl:attribute name="href">
          <xsl:text>#docx-bookmark_</xsl:text>
          <xsl:value-of select="@w:id"/>
        </xsl:attribute>
      <xsl:comment> bookmark end <xsl:for-each select="@w:name">='<xsl:value-of select="."/>'</xsl:for-each> </xsl:comment>
    </a>
  </xsl:template>

  <xsl:template match="w:p">
    <p>
      <!-- Copying a named style binding to @class -->
      <xsl:for-each select="w:pPr/w:pStyle">
        <!-- strip periods, colons and non-XML name chars (this includes spaces) -->
        <xsl:attribute name="class">
          <xsl:value-of select="xsw:safeClass(@w:val)"/>
        </xsl:attribute>
      </xsl:for-each>

      <!-- Also promoting (some) properties to CSS @style -->
      <xsl:variable name="style">
        <xsl:apply-templates mode="render-css" select="w:pPr"/>
      </xsl:variable>

      <!-- Adding the attribute only when there is a value. -->
      <xsl:if test="matches($style, '\S')">
        <xsl:attribute name="style" select="$style"/>
      </xsl:if>

      <xsl:if test="$debug">
        <xsl:apply-templates select="w:pPr" mode="build-properties"/>
      </xsl:if>

      <xsl:apply-templates select="*"/>
    </p>
  </xsl:template>

  <!-- br documented at http://officeopenxml.com/WPtextSpecialContent-break.php -->

  <xsl:template match="w:fldChar"/>

  <xsl:template match="w:br">
    <br class="br"/>
  </xsl:template>

  <!-- cr documented there too: yes, it's placeholder for CR -->
  <xsl:template match="w:cr">
    <br class="cr"/>
  </xsl:template>

  <xsl:template match="w:tbl">
    <table>
      <xsl:apply-templates select="w:tr"/>
    </table>
  </xsl:template>

  <xsl:template match="w:tr">
    <tr>
      <xsl:apply-templates select="w:tc"/>
    </tr>
  </xsl:template>

  <!--<xsl:template match="w:tc">
    <td>
      <xsl:apply-templates select="w:p"/>
    </td>
  </xsl:template>-->

  <!-- Drop in default traversal -->
  <xsl:template match="w:pPr"/>


  <!--<w:bookmarkStart w:id="1" w:name="book"/>-->
  <!-- <w:hyperlink w:anchor="book" w:history="1">
        <w:r w:rsidRPr="003D4C44">
          <w:rPr>
            <w:rStyle w:val="Hyperlink"/>
          </w:rPr>
          <w:t>Ipsum</w:t>
        </w:r>
      </w:hyperlink> -->

  <xsl:template match="w:hyperlink">
    <a>
      <!-- If we can, we will grab the target of an external link -->
      <xsl:for-each select="key('rels-by-id',@r:id,$relations-doc)">
        <xsl:attribute name="href" select="@Target"/>
      </xsl:for-each>
      <!-- Internal links -->
      <!-- Don't worry Saxon indexes these -->
      <xsl:for-each select="//w:bookmarkStart[@w:name=current()/@w:anchor]">
        <!-- Using SaxonId for this -->
        <xsl:attribute name="href" select="concat('#',@w:name)"/>
      </xsl:for-each>
    <xsl:apply-templates/>
    </a>
  </xsl:template>

  <xsl:template match="w:r">
    <xsl:variable name="literal-css">
      <xsl:apply-templates select="w:rPr" mode="render-css"/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="matches($literal-css, '\S')">
        <span style="{$literal-css}">
          <xsl:call-template name="format-components"/>
        </span>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="format-components"/>
      </xsl:otherwise>
    </xsl:choose>

  </xsl:template>

  <xsl:template name="format-components">
    <xsl:for-each-group select="* except w:rPr" group-adjacent="xsw:has-format(.)">
      <!--  current-grouping-key() is always true for some elements, and true for all when
              there is no w:rPr. The effect of the group-adjacent is to "bundle" elements
              to be wrapped in formatting, or not, depending on the element type. For example,
              footnote callouts that are expanded to footnotes are not wrapped, lest formatting
              for the callout be wrapped around the footnote in the result. -->
      <xsl:choose>
        <xsl:when test="current-grouping-key()">
          <!-- when the stuff is to be formatted, traverse to w:rPr carrying the group through. -->
          <xsl:apply-templates select="../w:rPr">
            <xsl:with-param name="contents" tunnel="yes">
              <xsl:apply-templates select="current-group()"/>
            </xsl:with-param>
          </xsl:apply-templates>
        </xsl:when>
        <xsl:otherwise>
          <!-- to get whitespace, for example -->
          <xsl:apply-templates select="current-group()"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each-group>
  </xsl:template>

  <!-- Nothing interesting here; keep moving. (Revise this if it ever changes.) -->
  <xsl:template match="w:instrText"/>

  <xsl:template match="w:endnoteReference" priority="3">
    <!-- All we have to go on is the @w:id ... so we take it -->
    <a class="endnoteReference" href="#en{@w:id}">
      <xsl:apply-templates/>
      <xsl:if test="empty(node())">
        <xsl:comment> (generated) </xsl:comment>
      </xsl:if>
    </a>
  </xsl:template>

  <xsl:template match="w:footnoteReference" priority="3">
    <!-- Just like the endnoteReference -->
    <a class="footnoteReference" href="#fn{@w:id}">
      <xsl:apply-templates/>
      <xsl:if test="empty(node())">
        <xsl:comment> (generated) </xsl:comment>
      </xsl:if>
    </a>
  </xsl:template>

  <!-- Again overriding the default behavior for w:r/*, to the same effect.
       Check and switch on when we do footnotes.
       See line 50 or so (template @match='w:body') -->
  <!--<xsl:template match="w:footnoteReference" priority="3">
    <div class="footnote_fetched">
      <xsl:apply-templates select="key('footnotes-by-id',@w:id,$footnotes-doc)"/>
    </div>
  </xsl:template>-->

  <!-- w:rPr works by pushing its contents through its children one at a time
       in sibling succession, given them each an opportunity to wrap the results. -->
  <!-- Individual templates matching w:rPr/* provide for the particular mappings into HTML. -->

  <!-- Amazingly, run properties set at the paragraph are at best redundant and not infrequently
       inconsistent with properties set on the contained runs. So they are ignored. -->
  <xsl:template match="w:pPr/w:rPr"/>

  <!-- When run properties are considered, they are rendered as follows. -->
  <xsl:template match="w:rPr">
    <xsl:param name="contents" select="()" tunnel="yes"/>
    <xsl:apply-templates select="*[1]">
      <!-- Tunneling <xsl:with-param name="contents" select="$contents"/>-->
    </xsl:apply-templates>
    <xsl:if test="empty(*)">
      <xsl:sequence select="$contents"/>
    </xsl:if>
  </xsl:template>

  <!-- Look ma! no modes! children of w:rPr perform a *sibling traversal*
       in order to wrap themselves sequentially in HTML (inline) wrappers. -->
  <!-- xsl:template/@priority must be used to assure a better match than the default. -->

  <!-- By default we name an element after its tag in Word ML (w: namespace). -->
  <xsl:template match="w:rPr/*">
    <xsl:element name="{local-name()}">
      <xsl:call-template name="tuck-next"/>
    </xsl:element>
  </xsl:template>

  <xsl:template priority="10" match="w:rPr/w:kern | w:rPr/w:b[@w:val='0'] | w:rPr/w:i[@w:val='0'] | w:rPr/w:u[@w:val=('0','none')] |
    w:rPr/w:smallCaps[@w:val='0'] | w:rPr/w:color[@w:val='000000']">
    <xsl:call-template name="tuck-next"/>
  </xsl:template>

  <!-- http://webapp.docx4java.org/OnlineDemo/ecma376/WordML/ST_VerticalAlignRun.html -->
  <!--<w:vertAlign w:val="superscript"/>-->
  <xsl:template priority="4" match="w:rPr/w:vertAlign[@w:val='superscript']">
    <!-- https://msdn.microsoft.com/en-us/library/documentformat.openxml.wordprocessing.boldcomplexscript(v=office.14).aspx -->
    <!-- But note this template is overridden below for most w:bCs as we consider it redundant when already bold. -->
    <sup>
      <xsl:call-template name="tuck-next"/>
    </sup>
  </xsl:template>

  <xsl:template priority="4" match="w:rPr/w:vertAlign[@w:val='subscript']">
    <!-- https://msdn.microsoft.com/en-us/library/documentformat.openxml.wordprocessing.boldcomplexscript(v=office.14).aspx -->
    <!-- But note this template is overridden below for most w:bCs as we consider it redundant when already bold. -->
    <sub>
      <xsl:call-template name="tuck-next"/>
    </sub>
  </xsl:template>

  <xsl:template priority="3" match="w:rPr/w:bCs">
    <!-- https://msdn.microsoft.com/en-us/library/documentformat.openxml.wordprocessing.boldcomplexscript(v=office.14).aspx -->
    <xsl:call-template name="tuck-next"/>
  </xsl:template>

  <xsl:template priority="3" match="w:rPr/w:rtl">
    <!-- https://msdn.microsoft.com/en-us/library/office/aa173442(v=office.11).aspx -->
    <xsl:call-template name="tuck-next"/>
  </xsl:template>

  <xsl:template priority="5" match="w:u[not(matches(@w:val, '\S'))]">
    <xsl:call-template name="tuck-next"/>
  </xsl:template>

  <!-- When there's an inline style, announce it. -->
  <xsl:template priority="5" match="w:rPr/w:rStyle">
    <span class="{@w:val}">
      <xsl:call-template name="tuck-next"/>
    </span>
  </xsl:template>

  <xsl:template match="w:tab">
    <!-- Not html, but we'll survive -->
    <tab/>
  </xsl:template>

  <!-- This should match any formatting we don't wish to see among wrapped inline elements;
       note that the same formatting properties may be detected in/by CSS reflection instead. -->
  <xsl:template priority="5"
    match="w:rPr/w:sz | w:rPr/w:szCs | w:rPr/w:rFonts | w:rPr/w:color | w:rPr/w:shd | w:rPr/w:smallCaps">
    <!-- Just do the next one. -->
    <xsl:call-template name="tuck-next"/>
  </xsl:template>

  <!-- Called to effect the sibling traversal among w:rPrr/* elements. -->
  <xsl:template name="tuck-next">
    <xsl:param name="contents" select="()" tunnel="yes"/>
    <!-- If there's more format, keep going. -->
    <xsl:apply-templates select="following-sibling::*[1]"/>
    <!-- If not go back to get the text. -->
    <xsl:if test="empty(following-sibling::*)">
      <xsl:sequence select="$contents"/>
    </xsl:if>
  </xsl:template>

  <xsl:function name="xsw:has-format" as="xs:boolean">
    <xsl:param name="n" as="node()"/>
    <xsl:variable name="n-is-callout" as="xs:boolean">
      <xsl:apply-templates select="$n" mode="is-callout"/>
    </xsl:variable>
    <xsl:sequence select="($n is $n/self::w:tab) or exists($n/../w:rPr) and not($n-is-callout)"/>
  </xsl:function>

  <!-- If we didn't want to see these wrapped in formatting ...
  <xsl:template match="w:footnoteReference | w:endnoteReference" mode="is-callout" as="xs:boolean">
    <xsl:sequence select="true()"/>
  </xsl:template>  -->

  <xsl:template match="*" mode="is-callout" as="xs:boolean">
    <xsl:sequence select="false()"/>
  </xsl:template>

<!-- mode 'build-properties' can be called on any w:pPr or w:rPr (paragraph or run properties element)
    to return an XML representation of formatting properties defined thereon.
    The XML uses CSS and pseudo-CSS syntax to ease rewriting into CSS.
  -->

  <xsl:template match="*" mode="build-properties"/>

  <xsl:template mode="build-properties" as="element()+" match="w:pPr">

    <xsl:apply-templates mode="#current" select="w:pStyle/key('styles-by-id',@w:val, $styles)"/>

    <xsw:paraStyles>
      <xsl:for-each select="w:pStyle">
        <xsl:attribute name="calls" select="@w:val"/>
      </xsl:for-each>
      <xsl:for-each select="../w:basedOn">
        <xsl:attribute name="based-on" select="@w:val"/>
      </xsl:for-each>
      <xsl:apply-templates mode="#current"/>
    </xsw:paraStyles>
  </xsl:template>

  <!-- Ignorable on paragraphs and paragraph styles. -->
  <xsl:template mode="build-properties"
    match="w:pPr/w:rPr"/>

  <!-- match w:style[@w:type='paragraph']/w:rPr to suppress style settings -->

  <xsl:template mode="build-properties" as="element()+" match="w:rPr">

    <xsl:apply-templates mode="#current" select="w:rStyle/key('styles-by-id',@w:val, $styles)"/>

    <xsw:runStyles>
      <xsl:for-each select="w:rStyle">
        <xsl:attribute name="calls" select="@w:val"/>
      </xsl:for-each>
      <xsl:for-each select="../w:basedOn">
        <xsl:attribute name="based-on" select="@w:val"/>
      </xsl:for-each>
      <xsl:apply-templates mode="#current"/>
    </xsw:runStyles>
  </xsl:template>

  <xsl:template mode="build-properties" as="element()*" match="w:style">
    <!--w:link pulls in character level styles - and gets us infinite loops ... -->
    <xsl:apply-templates mode="#current" select="w:basedOn/key('styles-by-id',@w:val, $styles)"/>
    <xsw:style name="{@w:styleId}">
      <xsl:apply-templates mode="#current"/>
    </xsw:style>
  </xsl:template>

  <xsl:template mode="build-properties" as="element()*" match="w:tblSstyle">
    <!--w:link pulls in character level styles - and gets us infinite loops ... -->
    <xsl:apply-templates mode="#current" select="key('styles-by-id',@w:val, $styles)"/>
    <xsw:style name="{@w:styleId}">
      <xsl:apply-templates mode="#current"/>
    </xsw:style>
  </xsl:template>

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:ind">
    <xsl:apply-templates mode="#current" select="@w:left | @w:right | @w:firstLine | @w:hanging"/>
  </xsl:template>

  <!--<w:outlineLvl w:val="1"/>-->

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:outlineLvl">
    <xsl:apply-templates mode="#current" select="@w:val"/>
  </xsl:template>

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:outlineLvl/@w:val">
    <xsw:prop name="xsweet-outline-level"><xsl:value-of select="."/></xsw:prop>
  </xsl:template>

  <!--<w:ilvl w:val="0"/>-->

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:numPr">
    <xsl:apply-templates mode="#current"/>
  </xsl:template>

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:ilvl">
    <xsl:apply-templates mode="#current" select="@w:val"/>
  </xsl:template>

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:ilvl/@w:val">
    <xsw:prop name="xsweet-list-level"><xsl:value-of select="."/></xsw:prop>
  </xsl:template>

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:spacing">
    <xsl:apply-templates mode="#current" select="@w:before | @w:after"/>
  </xsl:template>

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:ind/@* | w:spacing/@*">
    <xsl:variable name="property-name">
      <xsl:apply-templates mode="css-property" select="."/>
    </xsl:variable>
    <xsw:prop name="{$property-name}"><xsl:value-of select=". div 20"/>pt</xsw:prop>
  </xsl:template>

  <!-- With apologies, not supporting other values of text alignment in Word. -->
  <xsl:template priority="2" mode="build-properties"  as="element(xsw:prop)*"  match="w:jc[@w:val=('left','right','center','both')]">
    <xsw:prop name="text-align">
      <xsl:value-of select="if (@w:val = 'both') then 'justify' else @w:val"/>
    </xsw:prop>
  </xsl:template>

  <xsl:template priority="2" mode="build-properties" as="element(xsw:prop)*"  match="w:ind/@w:hanging">
    <xsw:prop name="text-indent">-<xsl:value-of select=". div 20"/>pt</xsw:prop>
    <xsw:prop name="padding-left"><xsl:value-of select=". div 20"/>pt</xsw:prop>
  </xsl:template>

  <xsl:template mode="build-properties" as="element(xsw:prop)*"
    match="w:rFonts[exists(@w:ascii | @w:cs | @w:hAnsi | @w:eastAsia)]">
    <xsw:prop name="font-family">
      <xsl:value-of select="(@w:ascii, @w:cs, @w:hAnsi, @w:eastAsia)[1]"/>
    </xsw:prop>
  </xsl:template>

  <!--
    2017-05-25 removing bold, italic and underline from build properties!
    b/c they should be inoperative at the pPr/rPr level
    and we reflect them via 'tucking' (i.e. producing 'u','b' and 'i') at the inline level. -->

  <!-- will become 'b' in regular traversal
       we need it, however, when in styles -->
  <xsl:template mode="build-properties"  as="element(xsw:prop)" match="w:style//w:b[not(@val=('0','none'))]">
    <xsw:prop name="font-weight">bold</xsw:prop>
  </xsl:template>

  <!-- will become 'i' -->
  <xsl:template mode="build-properties"  as="element(xsw:prop)" match="w:style//w:i[not(@val=('0','none'))]">
    <xsw:prop name="font-style">italic</xsw:prop>
  </xsl:template>

  <!-- will become 'u' -->
  <xsl:template mode="build-properties"  as="element(xsw:prop)" match="w:style//w:u[not(@val=('0','none'))]">
    <xsw:prop name="text-decoration">underline</xsw:prop>
  </xsl:template>

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:szCs[. = (../w:sz)]"/>

  <!-- Font size for complex scripts (szCs) is just noise. -->
  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:szCs"/>

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:sz">
    <xsw:prop name="font-size"><xsl:value-of select="@w:val div 2"/>pt</xsw:prop>
  </xsl:template>

  <xsl:template mode="build-properties"  as="element(xsw:prop)" match="w:smallCaps[not(@val=('0','none'))]">
    <xsw:prop name="font-variant">small-caps</xsw:prop>
  </xsl:template>

  <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:color">
    <xsl:if test="not(@w:val='000000')">
      <xsw:prop name="color">
        <xsl:value-of select="@w:val/replace(., '^\d', '#$0')"/>
      </xsw:prop>
    </xsl:if>
  </xsl:template>

  <xsl:template match="*" mode="render-css">
    <xsl:comment>
    <xsl:text> matching </xsl:text>
    <xsl:value-of select="name()"/>
    </xsl:comment>
  </xsl:template>

  <xsl:template mode="render-css transcribe-css" match="w:pPr | w:rPr | w:style" as="xs:string?">

    <xsl:variable name="styles-tree">
      <xsl:apply-templates select="." mode="build-properties"/>
    </xsl:variable>

    <!-- Building element proxy for CSS, thereby resolving overloaded properties (last one wins)
         Since mode 'build-properties' delivers the properties from furthest to closest, this
         has the effect of implementing the style cascade from the Word. -->
    <xsl:variable name="styleProxy" as="element(xsw:style)">
      <!-- We will have xsw:style font-size='14pt' font-weight='bold' etc. -->
      <xsw:style>
        <xsl:for-each select="$styles-tree//xsw:prop">
          <xsl:attribute name="{@name}" select="."/>
        </xsl:for-each>
      </xsw:style>
    </xsl:variable>

    <!-- Now we deliver a string of ; delimited constructs from the $styleProxy attributes -->
    <!-- replace(name(),'^xsweet','-xsweet')   -->
    <xsl:value-of separator="; " select="$styleProxy/@*/concat(name(),': ',.) "/>

    <!-- Used to apply templates in current mode: no more! <xsl:apply-templates mode="#current"/> -->

  </xsl:template>


  <xsl:template mode="css-property" match="w:spacing/@w:before">margin-top</xsl:template>
  <xsl:template mode="css-property" match="w:spacing/@w:after">margin-bottom</xsl:template>
  <xsl:template mode="css-property" match="w:ind/@w:left">margin-left</xsl:template>
  <xsl:template mode="css-property" match="w:ind/@w:right">margin-right</xsl:template>
  <xsl:template mode="css-property" match="w:ind/@w:firstLine">text-indent</xsl:template>



  <!-- Generating CSS from Word (paragraph and text) styles. -->

  <xsl:template match="w:styles">
    <style type="text/css">
      <xsl:apply-templates/>
    </style>
  </xsl:template>

  <xsl:template match="w:styles/*">
    <xsl:text>&#xA;.</xsl:text>
    <xsl:value-of select="xsw:safeClass(@w:styleId)"/>
    <!-- XXX Rewrite to use inheritance-override logic -->
    <xsl:text> { </xsl:text>
      <xsl:apply-templates select="." mode="writeCSS"/>
    <xsl:text> }</xsl:text>
  </xsl:template>

  <xsl:template mode="writeCSS" match="w:styles/*">

    <!-- To traverse to linked styles ... XXX don't need this since circular references are prevented in Word -->
    <xsl:param name="visited" select="()"/>

    <xsl:apply-templates mode="writeCSS"
      select="key('styles-by-id', (w:link/@w:val[false()] | w:basedOn/@w:val)[empty(. intersect $visited)])">
      <xsl:with-param name="visited" select="$visited, ."/>
    </xsl:apply-templates>

    <xsl:variable name="css-produced" as="xs:string*">
      <xsl:apply-templates select="w:pPr | w:rPr" mode="transcribe-css"/>
    </xsl:variable>

    <xsl:text>; </xsl:text>

    <xsl:text>/* </xsl:text>
    <xsl:value-of select="@w:styleId"/>
    <xsl:text>*/ </xsl:text>

    <!-- The css-produced already has ; internally -->
    <xsl:value-of select="$css-produced[matches(.,'\S')]" separator="; "/>


  </xsl:template>

  <xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    xmlns:rel="http://schemas.openxmlformats.org/package/2006/relationships"

    xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"

    xmlns="http://www.w3.org/1999/xhtml" xmlns:xsw="http://coko.foundation/xsweet"
    exclude-result-prefixes="#all">


    <xsl:template match="w:tc">
      <td>

        <xsl:variable name="style">
          <!-- fallback to table styles if tcPr is missing; when it is present it will do the traversal itself. -->
          <xsl:apply-templates mode="render-css" select="(w:tcPr, ancestor::w:tbl/w:tblPr)[1]">
            <xsl:with-param tunnel="yes" name="cell" select="."/>
          </xsl:apply-templates>
        </xsl:variable>

        <!-- Adding the attribute only when there is a value. -->
        <xsl:if test="matches($style, '\S')">
          <xsl:attribute name="style" select="$style"/>
        </xsl:if>
        <!-- spanning logic: column and row spanning accomplished by static query of the WordML -->
        <xsl:for-each select="w:tcPr/w:gridSpan">
          <xsl:attribute name="colspan" select="@w:val"/>
        </xsl:for-each>

        <xsl:if test="w:tcPr/w:vMerge[@w:val='restart']">
          <xsl:variable name="row-count" as="xs:integer">
            <xsl:apply-templates select="." mode="iterate-rowspan-count"/>
          </xsl:variable>
          <xsl:attribute name="rowspan" select="$row-count"/>
        </xsl:if>
        <xsl:apply-templates select="*"/>
      </td>
    </xsl:template>

    <xsl:template mode="iterate-rowspan-count" match="w:tc" as="xs:integer">
      <xsl:param name="so-far" select="0"/>
      <xsl:variable name="pos" select="xsw:column-position(.)"/>
      <!-- Going to add one by visiting a cell in the next row in the same position, set to merge -->
      <xsl:variable name="merged-row-cell" select="parent::w:tr/following-sibling::w:tr[1]/key('cell-by-position',$pos,.)
        [exists(w:tcPr/w:vMerge[not(@w:val='restart')]) ]"/>
      <xsl:apply-templates mode="iterate-rowspan-count" select="$merged-row-cell">
        <xsl:with-param name="so-far" select="$so-far + 1"/>
      </xsl:apply-templates>
      <!-- If not, we just report where we have gotten (including ourselves) -->
      <xsl:if test="empty($merged-row-cell)">
        <xsl:sequence select="$so-far + 1"/>
      </xsl:if>
    </xsl:template>

    <!-- speed up this stylesheet in some processors by matching only w:tbl[descendant::w:vMerge]//w:tc ? -->
    <xsl:key name="cell-by-position" match="w:tc" use="xsw:column-position(.)"/>

    <xsl:function name="xsw:column-position" as="xs:integer">
      <xsl:param name="cell" as="element(w:tc)"/>
      <xsl:sequence select="sum( $cell/(.|preceding-sibling::w:tc) / (w:tcPr/w:gridSpan/xs:integer(@w:val),1)[1] )"/>
    </xsl:function>

    <!-- Cells dropped because merged vertically into preceding rows -->
    <xsl:template match="w:tc[w:tcPr/w:vMerge[not(@w:val='restart')] ]"/>

    <xsl:template mode="render-css" match="w:tcPr | w:tblPr" as="xs:string?">
      <xsl:param tunnel="yes" required="yes" name="cell" as="element(w:tc)"/>

      <!-- xsw:cellStyles[xsw:prop] will be provided for each traversal -->
      <xsl:variable name="styles-tree">
        <!-- Also get styles in here? -->
        <xsl:apply-templates mode="build-properties" select="self::w:tcPr/ancestor::w:tbl/w:tblPr"/>
        <xsl:apply-templates mode="build-properties" select="."/>
      </xsl:variable>

      <!-- Building element proxy for CSS, thereby resolving overloaded properties (last one wins)
           Since mode 'build-properties' delivers the properties from furthest to closest, this
           has the effect of implementing the style cascade from the Word. -->
      <xsl:variable name="styleProxy" as="element(xsw:style)">
        <!-- We will have xsw:style font-size='14pt' font-weight='bold' etc. -->
        <xsw:style>
          <xsl:for-each select="$styles-tree//xsw:prop">
            <xsl:attribute name="{@name}" select="."/>
          </xsl:for-each>
        </xsw:style>
      </xsl:variable>

      <!-- Now we deliver a string of ; delimited constructs from the $styleProxy attributes -->
      <!-- replace(name(),'^xsweet','-xsweet')   -->
      <xsl:value-of separator="; " select="$styleProxy/@*/concat(name(),': ',.) "/>

      <!-- Used to apply templates in current mode: no more! <xsl:apply-templates mode="#current"/> -->

    </xsl:template>

    <xsl:template mode="build-properties" as="element()+" match="w:tblPr | w:tcPr">

      <xsl:apply-templates mode="#current" select="w:tblStyle/key('styles-by-id',@w:val, $styles)"/>

      <xsw:cellStyles>
        <!-- table cells have vertical align 'top' by default -->
        <xsw:prop name="vertical-align">top</xsw:prop>
        <!--<xsl:for-each select="w:rStyle">
          <xsl:attribute name="calls" select="@w:val"/>
        </xsl:for-each>
        <xsl:for-each select="../w:basedOn">
          <xsl:attribute name="based-on" select="@w:val"/>
        </xsl:for-each>-->
        <!-- Applying templates produces a sequence of xsw:prop elements -->
        <xsl:apply-templates mode="#current"/>
      </xsw:cellStyles>
    </xsl:template>

    <xsl:template mode="build-properties" match="w:tcBorders">
      <xsl:variable name="here" select="."/>
      <xsl:for-each select="('top','bottom','left','right')">
        <xsl:variable name="position" select="."/>
        <!-- wouldn't ordinarily do this but here it's expedient -->
        <xsl:apply-templates mode="#current" select="$here/child::*[local-name(.) eq $position]">
          <xsl:with-param name="position" tunnel="yes" as="xs:string" select="$position"/>
        </xsl:apply-templates>
      </xsl:for-each>
    </xsl:template>

    <xsl:template mode="build-properties" match="w:tblBorders">
      <xsl:param tunnel="yes" required="yes" name="cell"/>
      <!--<w:tblBorders>
        <w:top w:val="single" w:sz="4" w:space="0" w:color="auto"/>
        <w:left w:val="single" w:sz="4" w:space="0" w:color="auto"/>
        <w:bottom w:val="single" w:sz="4" w:space="0" w:color="auto"/>
        <w:right w:val="single" w:sz="4" w:space="0" w:color="auto"/>
        <w:insideH w:val="single" w:sz="4" w:space="0" w:color="auto"/>
        <w:insideV w:val="single" w:sz="4" w:space="0" w:color="auto"/>
      </w:tblBorders>
      For each cell we have to visit each of top, bottom, left and right, except these vary by cell position
      -->
      <xsl:variable name="topmost"    select="empty($cell/../preceding-sibling::w:tr)"/>
      <xsl:variable name="bottommost" select="empty($cell/../following-sibling::w:tr)"/>
      <xsl:variable name="leftmost"   select="empty($cell/preceding-sibling::w:tc)"/>
      <xsl:variable name="rightmost"  select="empty($cell/following-sibling::w:tc)"/>

      <xsl:apply-templates mode="#current" select="if ($topmost)    then w:top    else w:insideH">
        <xsl:with-param name="position" tunnel="yes" as="xs:string">top</xsl:with-param>
      </xsl:apply-templates>
      <xsl:apply-templates mode="#current" select="if ($bottommost) then w:bottom else w:insideH">
        <xsl:with-param name="position" tunnel="yes" as="xs:string">bottom</xsl:with-param>
      </xsl:apply-templates>
      <xsl:apply-templates mode="#current" select="if ($leftmost)   then w:left   else w:insideV">
        <xsl:with-param name="position" tunnel="yes" as="xs:string">left</xsl:with-param>
      </xsl:apply-templates>
      <xsl:apply-templates mode="#current" select="if ($rightmost)  then w:right  else w:insideV">
        <xsl:with-param name="position" tunnel="yes" as="xs:string">right</xsl:with-param>
      </xsl:apply-templates>
    </xsl:template>

    <xsl:template mode="build-properties"  as="element(xsw:prop)*" match="w:tblBorders/* | w:tcBorders/*">
      <!-- we have four properties we can acquire from w:val="single" w:sz="4" w:space="0" w:color="auto" -->
      <xsl:apply-templates select="@*" mode="#current"/>
    </xsl:template>

    <xsl:template mode="build-properties" as="element(xsw:prop)?" match="w:tblBorders/*/@* | w:tcBorders/*/@*"/>

    <xsl:template mode="build-properties" as="element(xsw:prop)" priority="1"
      match="w:tblBorders/*/@w:val | w:tcBorders/*/@w:val">
        <xsl:param name="position" tunnel="yes" as="xs:string" required="yes"/>
        <xsl:variable name="ms-border-style" select="."/>
        <xsw:prop name="border-{$position}-style">
          <xsl:value-of select="$border-map/xsw:border[@ms-style=$ms-border-style]/../@css-style"/>
        </xsw:prop>
      </xsl:template>

    <xsl:template mode="build-properties" as="element(xsw:prop)?" priority="1"
      match="w:tblBorders/*/@w:sz | w:tcBorders/*/@w:sz">
      <xsl:param name="position" tunnel="yes" as="xs:string" required="yes"/>
      <!-- Table borders being line borders they convert to 1/8 pt
           However 'double' borders come out better scaled to 1/2. -->
      <xsl:if test="not(. = '0')">
        <xsl:variable name="scale-factor"
          select="if (../@w:val = $border-map[@css-style='double']/xsw:border/@ms-style) then 2 else 8"/>
        <xsw:prop name="border-{$position}-width">
          <xsl:value-of select="number(.) div $scale-factor"/>
          <xsl:text>pt</xsl:text>
        </xsw:prop>
      </xsl:if>
    </xsl:template>

      <xsl:template mode="build-properties" as="element(xsw:prop)?" priority="1"
        match="w:tblBorders/*/@w:space | w:tcBorders/*/@w:space">
        <xsl:param name="position" tunnel="yes" as="xs:string" required="yes"/>
        <!-- Represented directly in point values according to http://officeopenxml.com/WPtableBorders.php -->
        <xsl:if test="not(.='0')">
          <xsw:prop name="padding-{$position}">
          <xsl:value-of select="."/>
          <xsl:text>pt</xsl:text>
        </xsw:prop>
        </xsl:if>
      </xsl:template>

    <xsl:template mode="build-properties"  as="element(xsw:prop)*" priority="1"
      match="w:tblBorders/*/@w:color | w:tcBorders/*/@w:color">
      <xsl:param name="position" tunnel="yes" as="xs:string" required="yes"/>
      <xsl:if test="not(.=('000000','auto'))">
        <xsw:prop name="border-{$position}-color">
          <xsl:value-of select="replace(., '^\d', '#$0')"/>
        </xsw:prop>
      </xsl:if>
    </xsl:template>

    <xsl:template mode="build-properties"  as="element(xsw:prop)*" priority="1"
      match="w:vAlign">
      <!--  <w:vAlign w:val="top"/>
          <w:vAlign w:val="center"/>
          <w:vAlign w:val="bottom"/>
      http://officeopenxml.com/WPtableCellProperties-verticalAlignment.php

      These map to the following CSS attributes:
        vertical-align: top
        vertical-align: middle
        vertical-align: bottom-->
      <xsw:prop name="vertical-align">
        <xsl:value-of select="if (string(@w:val) eq 'center') then 'middle' else string(@w:val)"/>
      </xsw:prop>
    </xsl:template>



    <!--See http://officeopenxml.com/WPtableBorders.php-->
    <xsl:variable name="border-map" as="element()*">
      <xsw:border css-style="none">
        <xsw:border ms-style="none"><!-- no border--></xsw:border>
        <xsw:border ms-style="nil"><!-- no border--></xsw:border>
      </xsw:border>

      <xsw:border css-style="hidden"/>

      <xsw:border css-style="dotted">
        <xsw:border ms-style="dotted"><!-- a dotted line--></xsw:border>
        <xsw:border ms-style="dotDotDash"><!-- a line with a repeating dot - dot - dash sequence--></xsw:border>
      </xsw:border>

      <xsw:border css-style="dashed">
        <xsw:border ms-style="dotDash"><!-- a line with alternating dots and dashes--></xsw:border>
        <xsw:border ms-style="dashSmallGap"><!-- a dashed line with small gaps--></xsw:border>
        <xsw:border ms-style="dashed"><!-- a dashed line--></xsw:border>
        <xsw:border ms-style="dashDotStroked"><!-- a line with a series of alternating thin and thick strokes--></xsw:border>
      </xsw:border>

      <xsw:border css-style="solid">
        <xsw:border ms-style="wave"><!-- a wavy line--></xsw:border>
        <xsw:border ms-style="single"><!-- a single line--></xsw:border>
        <xsw:border ms-style="thick"><!-- a single line--></xsw:border>
      </xsw:border>

      <xsw:border css-style="double">
        <xsw:border ms-style="doubleWave"><!-- a double wavy line--></xsw:border>
        <xsw:border ms-style="double"><!-- a double line--></xsw:border>
        <xsw:border ms-style="triple"><!-- a triple line--></xsw:border>
        <xsw:border ms-style="thickThinLargeGap"><!-- a thick line contained within a thin line with a large-sized intermediate gap--></xsw:border>
        <xsw:border ms-style="thickThinMediumGap"><!-- a thick line contained within a thin line with a medium-sized intermediate gap--></xsw:border>
        <xsw:border ms-style="thickThinSmallGap"><!-- a thick line contained within a thin line with a small intermediate gap--></xsw:border>
        <xsw:border ms-style="thinThickLargeGap"><!-- a thin line contained within a thick line with a large-sized intermediate gap--></xsw:border>
        <xsw:border ms-style="thinThickMediumGap"><!-- a thick line contained within a thin line with a medium-sized intermediate gap--></xsw:border>
        <xsw:border ms-style="thinThickSmallGap"><!-- a thick line contained within a thin line with a small intermediate gap--></xsw:border>
        <xsw:border ms-style="thinThickThinLargeGap"><!-- a thin-thick-thin line with a large gap--></xsw:border>
        <xsw:border ms-style="thinThickThinMediumGap"><!-- a thin-thick-thin line with a medium gap--></xsw:border>
        <xsw:border ms-style="thinThickThinSmallGap"><!-- a thin-thick-thin line with a small gap--></xsw:border>
      </xsw:border>

      <xsw:border css-style="groove">
        <xsw:border ms-style="threeDEngrave"><!-- a three-staged gradient like, getting darker away from the paragraph--></xsw:border>
      </xsw:border>

      <xsw:border css-style="ridge">
        <xsw:border ms-style="threeDEmboss"><!-- a three-staged gradient line, getting darker towards the paragraph--></xsw:border>
      </xsw:border>

      <xsw:border css-style="inset">
        <xsw:border ms-style="inset"><!-- an inset set of lines--></xsw:border>
      </xsw:border>

      <xsw:border css-style="outset">
        <xsw:border ms-style="outset"><!-- an outset set of lines--></xsw:border>
      </xsw:border>

    </xsl:variable>



  </xsl:stylesheet>
</xsl:stylesheet>
