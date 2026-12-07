<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:wega="http://xquery.weber-gesamtausgabe.de/webapp/functions/utilities"
    xmlns:tei="http://www.tei-c.org/ns/1.0" xmlns:rng="http://relaxng.org/ns/structure/1.0"
    xmlns:teix="http://www.tei-c.org/ns/Examples"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" version="2.0">
    <xsl:output encoding="UTF-8" method="html" omit-xml-declaration="yes" indent="no"/>
    <xsl:param name="createSecNos" select="false()"/>
    <xsl:param name="secNoOffset" select="0"/>
    <xsl:param name="uri"/>
    <xsl:strip-space elements="*"/>
    <xsl:preserve-space elements="tei:q tei:quote tei:cell tei:p tei:hi tei:persName tei:rs tei:workName tei:characterName tei:placeName tei:code tei:eg tei:item tei:head tei:date tei:orgName tei:note tei:lem tei:rdg tei:add tei:desc tei:label"/>
    <xsl:include href="common_link.xsl"/>
    <xsl:include href="common_main.xsl"/>
	<xsl:include href="tagdocs.xsl"/>
    <xsl:include href="apparatus.xsl"/>
    
    <xsl:template match="/">
        <xsl:apply-templates/>
    </xsl:template>

    <!-- wird nie benutzt, oder?! -->
    <!--<xsl:template match="tei:text">
        <xsl:element name="div">
            <xsl:attribute name="class" select="'docText'"/>
            <xsl:apply-templates select="./tei:body/tei:div[@xml:lang=$lang] | ./tei:body/tei:divGen"/>
        </xsl:element>
    </xsl:template>-->
    
    <xsl:template match="tei:body">
        <xsl:apply-templates/>
    </xsl:template>
    
    <xsl:template match="tei:back">
        <xsl:apply-templates/>
    </xsl:template>

    <xsl:template match="tei:divGen[@type='toc']">
        <xsl:call-template name="createToc">
            <xsl:with-param name="lang" select="$lang"/>
        </xsl:call-template>
    </xsl:template>
    
    <xsl:template match="tei:divGen[@type='endNotes']">
        <xsl:call-template name="createEndnotesFromNotes"/>
    </xsl:template>

    <xsl:template match="tei:div">
        <xsl:variable name="uniqueID">
            <xsl:choose>
                <xsl:when test="@xml:id">
                    <xsl:value-of select="@xml:id"/>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:value-of select="generate-id()"/>
                </xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:element name="div">
            <xsl:attribute name="id" select="$uniqueID"/>
            <xsl:if test="@type">
                <xsl:attribute name="class" select="@type"/>
            </xsl:if>
            <xsl:if test="matches(@xml:id, '^para\d+$')">
                <xsl:call-template name="create-para-label">
                    <xsl:with-param name="no" select="substring-after(@xml:id, 'para')"/>
                </xsl:call-template>
            </xsl:if>
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>

    <xsl:template match="tei:head[not(@type='sub')][parent::tei:div]">
<!--        <xsl:choose>-->
<!--            <xsl:when test="//tei:divGen">-->
                <!-- Überschrift h2 für Editionsrichtlinien und Weber-Biographie -->
                <xsl:element name="{concat('h', count(ancestor::tei:div) +1)}">
                    <xsl:attribute name="id">
                        <xsl:choose>
                            <xsl:when test="@xml:id">
                                <xsl:value-of select="@xml:id"/>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="generate-id()"/>
                            </xsl:otherwise>
                        </xsl:choose>
                    </xsl:attribute>
                    <xsl:if test="$createSecNos and not(./following::tei:divGen)">
                        <xsl:call-template name="createSecNo">
                            <xsl:with-param name="div" select="parent::tei:div"/>
                            <xsl:with-param name="lang" select="$lang"/>
                        </xsl:call-template>
                        <xsl:text> </xsl:text>
                    </xsl:if>
                    <xsl:apply-templates/>
                </xsl:element>
<!--            </xsl:when>-->
            <!--<xsl:otherwise>
                <!-\- Ebenfalls h2 für Indexseite und Impressum -\->
                <xsl:element name="{concat('h', count(ancestor::tei:div) +1)}">
                    <xsl:apply-templates/>
                </xsl:element>
            </xsl:otherwise>-->
        <!--</xsl:choose>-->
    </xsl:template>

    <xsl:template match="tei:head[@type='sub']">
        <xsl:element name="h3">
            <xsl:apply-templates select="@xml:id"/>
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>

    <xsl:template match="tei:ab">
        <xsl:element name="div">
            <xsl:apply-templates select="@xml:id"/>
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>
    
    <xsl:template match="tei:code">
        <xsl:element name="code">
            <xsl:apply-templates select="@xml:id"/>
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>
    
    <xsl:template match="tei:gloss[parent::tei:eg]">
        <xsl:element name="div">
            <xsl:apply-templates select="@xml:id"/>
            <xsl:attribute name="class" select="'card-header'"/>
            <xsl:element name="h4">
                <xsl:attribute name="class" select="'card-title'"/>
                <xsl:apply-templates/>
            </xsl:element>
        </xsl:element>
    </xsl:template>

    <xsl:template match="tei:address">
        <xsl:element name="ul">
            <xsl:apply-templates select="@xml:id"/>
            <xsl:attribute name="class" select="'contactAddress'"/>
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>

    <xsl:template match="tei:addrLine">
        <xsl:element name="li">
            <xsl:apply-templates select="@xml:id"/>
            <xsl:choose>
                <xsl:when test="@n='telephone'">
                    <xsl:value-of select="concat(wega:getLanguageString('tel',$lang), ': ')"/>
                    <xsl:element name="a">
                        <xsl:attribute name="href" select="concat('tel:', replace(normalize-space(.), '-|–|(\(0\))|\s', ''))"/>
                        <xsl:apply-templates/>
                    </xsl:element>
                </xsl:when>
                <xsl:when test="@n='fax'">
                    <xsl:value-of select="concat(wega:getLanguageString('fax',$lang), ': ', .)"/>
                </xsl:when>
                <xsl:when test="@n='email'">
                    <xsl:element name="a">
                        <xsl:attribute name="class" select="'obfuscate-email'"/>
                        <xsl:apply-templates/>
                    </xsl:element>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:value-of select="."/>
                </xsl:otherwise>
            </xsl:choose>
        </xsl:element>
    </xsl:template>
    
    <xsl:template match="tei:note[@type=('commentary','definition','textConst')]" priority="2">
        <xsl:call-template name="popover">
            <xsl:with-param name="marker" select="'arabic'"/>
        </xsl:call-template>
    </xsl:template>
    
    <xsl:template match="tei:listBibl">
        <xsl:element name="ul">
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>
    
    <xsl:template match="tei:bibl[parent::tei:listBibl]">
        <xsl:element name="li">
            <xsl:apply-templates/>
        </xsl:element>
    </xsl:template>
    
    <!--
        Return the label of the year pill for an event within a timeline:
        the year the event starts in, taken from @when or @from.
        (The schema requires one of them; '?' only shows up in invalid documents.)
    -->
    <xsl:function name="wega:timeline-pill" as="xs:string">
        <xsl:param name="event" as="element(tei:event)"/>
        <xsl:param name="lang" as="xs:string"/>
        <xsl:sequence select="wega:timeline-year(string(($event/@when, $event/@from)[1]), $lang)"/>
    </xsl:function>

    <!--
        Return a date of an event within a timeline as xs:date, so that its parts can be read
        independently of its form (dates BC have a leading minus sign):
        a year or a year with month becomes its first day; the empty sequence for anything else
    -->
    <xsl:function name="wega:timeline-date" as="xs:date?">
        <xsl:param name="date" as="xs:string"/>
        <xsl:sequence select="
            if ($date castable as xs:date) then xs:date($date)
            else if (concat($date, '-01') castable as xs:date) then xs:date(concat($date, '-01'))
            else if (concat($date, '-01-01') castable as xs:date) then xs:date(concat($date, '-01-01'))
            else ()"/>
    </xsl:function>

    <!--
        Return the year of a date of an event within a timeline as it is displayed:
        "1994", or "700 v. Chr." / "700 BC" for a year BC; '?' if there is no valid date
    -->
    <xsl:function name="wega:timeline-year" as="xs:string">
        <xsl:param name="date" as="xs:string"/>
        <xsl:param name="lang" as="xs:string"/>
        <xsl:variable name="year" select="year-from-date(wega:timeline-date($date))" as="xs:integer?"/>
        <xsl:sequence select="if (empty($year)) then '?' else if ($year lt 0) then replace(wega:getLanguageString('BC', $lang), '%1', string(abs($year))) else string($year)"/>
    </xsl:function>

    <!--
        Return the precision of a date of an event within a timeline:
        3 for a full date (1994-03-15), 2 for a year with month (1994-03), 1 for a year (1994)
    -->
    <xsl:function name="wega:timeline-date-precision" as="xs:integer">
        <xsl:param name="date" as="xs:string"/>
        <xsl:sequence select="if ($date castable as xs:date) then 3 else if ($date castable as xs:gYearMonth) then 2 else 1"/>
    </xsl:function>

    <!--
        Format a date of an event within a timeline as precisely as it is given:
        "15. März" / "March 15" for a full date, "März" / "March" for a year with month.
        The year is added if $with-year is set, or if the year is all there is.
    -->
    <xsl:function name="wega:timeline-format-date" as="xs:string">
        <xsl:param name="date" as="xs:string"/>
        <xsl:param name="with-year" as="xs:boolean"/>
        <xsl:param name="lang" as="xs:string"/>
        <xsl:variable name="precision" select="wega:timeline-date-precision($date)" as="xs:integer"/>
        <xsl:variable name="year" select="wega:timeline-year($date, $lang)"/>
        <xsl:variable name="month" select="if ($precision ge 2) then wega:getLanguageString(concat('month', month-from-date(wega:timeline-date($date))), $lang) else ()"/>
        <xsl:variable name="day" select="if ($precision eq 3) then string(day-from-date(wega:timeline-date($date))) else ()"/>
        <xsl:choose>
            <xsl:when test="$precision eq 1">
                <xsl:sequence select="$year"/>
            </xsl:when>
            <xsl:when test="$precision eq 2">
                <xsl:sequence select="string-join(($month, $year[$with-year]), ' ')"/>
            </xsl:when>
            <xsl:when test="$lang eq 'de'">
                <xsl:sequence select="string-join((concat($day, '.'), $month, $year[$with-year]), ' ')"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:sequence select="concat($month, ' ', $day, if ($with-year) then concat(', ', $year) else '')"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:function>

    <!--
        Return the date detail of an event within a timeline: everything the date
        attributes say beyond the year of the pill, e.g.
            when="1994-03-15"                        15. März
            when="1994-03"                           März
            from="1991-10-01"                        ab 1. Oktober
            from="1991"                              ab 1991
            from="1994-03-15" to="1994-03-18"        15.–18. März
            from="1994-02-28" to="1994-03-03"        28. Februar – 3. März
            from="1994-12-30" to="1995-01-02"        30. Dezember 1994 – 2. Januar 1995
            from="1994-03-15" to="1995"              ab 15. März bis 1995
            from="1985" to="1986"                    1985 bis 1986
        The empty sequence is returned if there is nothing to add (e.g. when="1994").
        A year with month (1994-03) is supported here although the schema does not allow it yet.
    -->
    <xsl:function name="wega:timeline-date-detail" as="xs:string?">
        <xsl:param name="event" as="element(tei:event)"/>
        <xsl:param name="lang" as="xs:string"/>
        <xsl:variable name="from" select="string($event/@from)"/>
        <xsl:variable name="to" select="string($event/@to)"/>
        <xsl:variable name="from-precision" select="wega:timeline-date-precision($from)" as="xs:integer"/>
        <xsl:variable name="to-precision" select="wega:timeline-date-precision($to)" as="xs:integer"/>
        <!-- '=' instead of 'eq': with a missing date it is false, not the empty sequence -->
        <xsl:variable name="same-year" select="year-from-date(wega:timeline-date($from)) = year-from-date(wega:timeline-date($to))" as="xs:boolean"/>
        <xsl:variable name="same-month" select="$same-year and month-from-date(wega:timeline-date($from)) = month-from-date(wega:timeline-date($to))" as="xs:boolean"/>
        <xsl:variable name="detail" as="xs:string?">
            <xsl:choose>
                <!-- a single date: day and month, or the month -->
                <xsl:when test="$event/@when">
                    <xsl:sequence select="wega:timeline-format-date($event/@when, false(), $lang)[wega:timeline-date-precision($event/@when) gt 1]"/>
                </xsl:when>
                <xsl:when test="not($event/@from)"/>
                <!-- open-ended -->
                <xsl:when test="not($event/@to)">
                    <xsl:sequence select="replace(wega:getLanguageString('fromOnwards', $lang), '%1', wega:timeline-format-date($from, false(), $lang))"/>
                </xsl:when>
                <!-- both ends are given to the day or to the month: a compact range -->
                <xsl:when test="$from-precision gt 1 and $from-precision eq $to-precision">
                    <xsl:choose>
                        <xsl:when test="$from eq $to or ($from-precision eq 2 and $same-month)">
                            <xsl:sequence select="wega:timeline-format-date($from, false(), $lang)"/>
                        </xsl:when>
                        <!-- days within one month: "15.–18. März" / "March 15–18" -->
                        <xsl:when test="$from-precision eq 3 and $same-month">
                            <xsl:variable name="from-day" select="day-from-date(wega:timeline-date($from))"/>
                            <xsl:variable name="to-date" select="wega:timeline-format-date($to, false(), $lang)"/>
                            <xsl:sequence select="if ($lang eq 'de') then concat($from-day, '.–', $to-date) else concat(substring-before($to-date, ' '), ' ', $from-day, '–', substring-after($to-date, ' '))"/>
                        </xsl:when>
                        <xsl:otherwise>
                            <xsl:sequence select="concat(wega:timeline-format-date($from, not($same-year), $lang), ' – ', wega:timeline-format-date($to, not($same-year), $lang))"/>
                        </xsl:otherwise>
                    </xsl:choose>
                </xsl:when>
                <!-- the ends differ in precision (or are years only): each end as far as it adds something -->
                <xsl:otherwise>
                    <xsl:variable name="start" select="wega:timeline-format-date($from, false(), $lang)[$from-precision gt 1]"/>
                    <xsl:variable name="end" select="wega:timeline-format-date($to, not($same-year), $lang)[$to-precision gt 1 or not($same-year)]"/>
                    <xsl:sequence select="
                        if (exists($start) and exists($end)) then replace(replace(wega:getLanguageString('fromOnwardsUntil', $lang), '%1', $start), '%2', $end)
                        else if (exists($start)) then replace(wega:getLanguageString('fromOnwards', $lang), '%1', $start)
                        else if (exists($end)) then replace(replace(wega:getLanguageString('fromUntil', $lang), '%1', wega:timeline-year($from, $lang)), '%2', $end)
                        else ()"/>
                </xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:sequence select="$detail[normalize-space()]"/>
    </xsl:function>

    <!--
        Check whether an event within a timeline is placed on the left side of the axis.
        The right side is the default, only highlighted events are placed on the left.
    -->
    <xsl:function name="wega:timeline-left" as="xs:boolean">
        <xsl:param name="event" as="element(tei:event)"/>
        <xsl:sequence select="$event/@subtype = 'highlight'"/>
    </xsl:function>

    <!--
        Timeline: events on a side-switching axis, grouped by year.
        Adjacent events with the same year pill label form one group;
        the document order is authoritative (no sorting).
        The classes 'left', 'exit-left' and 'bend' describe the course of the axis
        and are turned into line segments and S-curves by the CSS.
    -->
    <xsl:template match="tei:listEvent[@type='timeline']">
        <xsl:element name="ol">
            <xsl:attribute name="class" select="string-join(('tei', local-name(), @type), '_')"/>
            <xsl:for-each-group select="tei:event" group-adjacent="wega:timeline-pill(., $lang)">
                <xsl:variable name="first" select="current-group()[1]" as="element(tei:event)"/>
                <xsl:variable name="prev" select="$first/preceding-sibling::tei:event[1]" as="element(tei:event)?"/>
                <!--
                    left: the group starts on the left side (= side of the pill)
                    exit-left: the group ends on the left side (for the connector to the next group)
                    bend: the axis switches sides at the group boundary
                -->
                <xsl:variable name="classes" as="xs:string*" select="(
                    'left'[wega:timeline-left($first)],
                    'exit-left'[wega:timeline-left(current-group()[last()])],
                    'bend'[exists($prev) and wega:timeline-left($prev) ne wega:timeline-left($first)]
                    )"/>
                <xsl:element name="li">
                    <xsl:if test="exists($classes)">
                        <xsl:attribute name="class" select="string-join($classes, ' ')"/>
                    </xsl:if>
                    <xsl:element name="span">
                        <xsl:attribute name="class" select="'year'"/>
                        <xsl:value-of select="current-grouping-key()"/>
                    </xsl:element>
                    <xsl:element name="ul">
                        <xsl:apply-templates select="current-group()"/>
                    </xsl:element>
                </xsl:element>
            </xsl:for-each-group>
        </xsl:element>
    </xsl:template>

    <xsl:template match="tei:event[parent::tei:listEvent/@type='timeline']">
        <xsl:variable name="prev" select="preceding-sibling::tei:event[1]" as="element(tei:event)?"/>
        <!--
            the event type doubles as CSS class (icon and color);
            bend: the axis switches sides within a group
            (side changes at group boundaries are handled on the group)
        -->
        <xsl:variable name="classes" as="xs:string*" select="(
            @type,
            'left'[wega:timeline-left(current())],
            'bend'[exists($prev)
                and wega:timeline-pill($prev, $lang) = wega:timeline-pill(current(), $lang)
                and wega:timeline-left($prev) ne wega:timeline-left(current())]
            )"/>
        <xsl:element name="li">
            <xsl:attribute name="class" select="string-join($classes, ' ')"/>
            <!--
                date detail, displayed on the opposite side of the axis:
                the wording of the editors (desc type="date") if there is one,
                otherwise computed from the date attributes
            -->
            <xsl:variable name="date-desc" select="tei:desc[@type='date'][normalize-space()][1]" as="element(tei:desc)?"/>
            <xsl:variable name="date-detail" select="wega:timeline-date-detail(., $lang)" as="xs:string?"/>
            <xsl:if test="exists($date-desc) or exists($date-detail)">
                <!-- a span, not an HTML time element: the date detail is free text (e.g. "ab 1991") -->
                <xsl:element name="span">
                    <xsl:attribute name="class" select="'date'"/>
                    <xsl:choose>
                        <xsl:when test="exists($date-desc)">
                            <xsl:apply-templates select="$date-desc/node()"/>
                        </xsl:when>
                        <xsl:otherwise>
                            <xsl:value-of select="$date-detail"/>
                        </xsl:otherwise>
                    </xsl:choose>
                </xsl:element>
            </xsl:if>
            <!-- event card -->
            <xsl:element name="div">
                <xsl:element name="strong">
                    <xsl:apply-templates select="tei:label/node()"/>
                </xsl:element>
                <xsl:apply-templates select="tei:figure"/>
                <xsl:for-each select="tei:desc[not(@type='date')]">
                    <xsl:element name="p">
                        <xsl:apply-templates/>
                    </xsl:element>
                </xsl:for-each>
            </xsl:element>
        </xsl:element>
    </xsl:template>

    <!-- Create section numbers for headings   -->
    <xsl:template name="createSecNo">
        <xsl:param name="div"/>
        <xsl:param name="lang"/>
        <xsl:param name="dot" select="false()"/>
        <xsl:variable name="offset" as="xs:integer">
            <xsl:choose>
                <xsl:when test="$div/ancestor::tei:div">
                    <xsl:value-of select="0"/>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:value-of select="$secNoOffset"/>
                </xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:if test="$div/parent::tei:div">
            <xsl:call-template name="createSecNo">
                <xsl:with-param name="div" select="$div/parent::tei:div"/>
                <xsl:with-param name="lang" select="$lang"/>
                <xsl:with-param name="dot" select="true()"/>
            </xsl:call-template>
        </xsl:if>
        <xsl:variable name="preceding-divs" as="node()*">
            <!-- when xml:lang information is present only the respective divs need to be taken into account -->
            <xsl:choose>
                <xsl:when test="$div/ancestor-or-self::tei:div/@xml:lang">
                    <xsl:sequence select="$div/preceding-sibling::tei:div[not(following::tei:divGen)][tei:head][ancestor-or-self::tei:div/@xml:lang=$lang]"/>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:sequence select="$div/preceding-sibling::tei:div[not(following::tei:divGen)][tei:head]"/>
                </xsl:otherwise>
            </xsl:choose>
        </xsl:variable>
        <xsl:value-of select="count($preceding-divs) + 1 +$offset"/>
        <xsl:if test="$dot">
            <xsl:text>.&#8201;</xsl:text>
        </xsl:if>
    </xsl:template>

    <!-- Create table of contents   -->
    <xsl:template name="createToc">
        <xsl:param name="lang" as="xs:string?"/>
        <xsl:element name="div">
            <xsl:attribute name="id" select="'toc'"/>
            <xsl:element name="h2">
                <xsl:value-of select="wega:getLanguageString('toc', $lang)"/>
            </xsl:element>
            <xsl:element name="ul">
                <xsl:for-each select="//tei:head[not(@type='sub')][ancestor::tei:div/string(@xml:lang) = ($lang, '')][preceding::tei:divGen[@type='toc']][parent::tei:div] | //tei:divGen[@type='endNotes']">
                    <xsl:element name="li">
                    	<xsl:attribute name="class" select="concat('secLevel', count(ancestor::tei:div))"/>
                        <xsl:element name="a">
                            <xsl:attribute name="href">
                                <xsl:choose>
                                    <xsl:when test="parent::tei:div[@xml:id]">
                                        <xsl:value-of select="concat('#', parent::tei:div/@xml:id)"/>
                                    </xsl:when>
                                    <xsl:when test="self::tei:divGen">
                                        <xsl:value-of select="concat('#', @type)"/>
                                    </xsl:when>
                                    <xsl:otherwise>
                                        <xsl:value-of select="concat('#', generate-id())"/>
                                    </xsl:otherwise>
                                </xsl:choose>
                            </xsl:attribute>
                            <xsl:if test="$createSecNos">
                                <xsl:call-template name="createSecNo">
                                    <xsl:with-param name="div" select="parent::tei:div"/>
                                    <xsl:with-param name="lang" select="$lang"/>
                                </xsl:call-template>
                                <xsl:text> </xsl:text>
                            </xsl:if>
                            <xsl:choose>
                                <xsl:when test="self::tei:divGen">
                                    <xsl:value-of select="wega:getLanguageString('endNotes', $lang)"/>
                                </xsl:when>
                                <xsl:otherwise>
                                    <xsl:value-of select="."/>
                                </xsl:otherwise>
                            </xsl:choose>
                        </xsl:element>
                    </xsl:element>
                </xsl:for-each>
            </xsl:element>
        </xsl:element>
    </xsl:template>

    <xsl:template name="create-para-label">
        <!--<xsl:param name="lang" tunnel="yes"/>-->
        <xsl:param name="no"/>
        <xsl:element name="span">
            <xsl:attribute name="class" select="'para-label'"/>
            <xsl:value-of select="concat('§ ', $no)"/>
        </xsl:element>
    </xsl:template>
    
    <xsl:template name="createEndnotesFromNotes">
        <xsl:element name="div">
            <xsl:attribute name="id" select="'endNotes'"/>
            <xsl:element name="{concat('h', count(ancestor::tei:div) + 2)}">
                <xsl:value-of select="wega:getLanguageString('endNotes', $lang)"/>
            </xsl:element>
            <xsl:element name="ol">
                <xsl:attribute name="class">endNotes</xsl:attribute>
                <xsl:for-each select="//tei:note[@type=('commentary','definition','textConst')]">
                    <xsl:element name="li">
                        <xsl:attribute name="id" select="./@xml:id"/>
                        <xsl:attribute name="data-title" select="concat(wega:getLanguageString('endNote', $lang), '&#160;', position())"/>
                        <xsl:element name="a">
                            <xsl:attribute name="class">endnote_backlink</xsl:attribute>
                            <xsl:attribute name="href" select="wega:get-backref-link(@xml:id)"/>
                            <xsl:value-of select="position()"/>
                        </xsl:element>
                        <xsl:apply-templates/>
                    </xsl:element>
                </xsl:for-each>
            </xsl:element>
        </xsl:element>
    </xsl:template>
    
    <xsl:template match="*" mode="verbatim">
        <xsl:param name="indent-increment" select="'   '"/>
        <xsl:param name="indent" select="'&#xA;'"/>
        
        <!-- indent the opening tag; unless it's the root element -->
        <xsl:if test="not(parent::teix:egXML)">
            <xsl:value-of select="$indent"/>
        </xsl:if>
        
        <!-- Begin opening tag -->
        <xsl:text>&lt;</xsl:text>
        <xsl:value-of select="name()"/>
        
        <!-- Namespaces -->
        <xsl:for-each select="namespace::*[not(starts-with(., 'http://www.tei-c.org') or . eq 'http://www.w3.org/XML/1998/namespace')]">
            <xsl:text> xmlns</xsl:text>
            <xsl:if test="name() != ''">
                <xsl:text>:</xsl:text>
                <xsl:value-of select="name()"/>
            </xsl:if>
            <xsl:text>='</xsl:text>
            <xsl:call-template name="verbatim-xml">
                <xsl:with-param name="text" select="."/>
            </xsl:call-template>
            <xsl:text>'</xsl:text>
        </xsl:for-each>
        
        <!-- Attributes -->
        <xsl:for-each select="@*">
            <xsl:text> </xsl:text>
            <xsl:value-of select="name()"/>
            <xsl:text>='</xsl:text>
            <xsl:call-template name="verbatim-xml">
                <xsl:with-param name="text" select="."/>
            </xsl:call-template>
            <xsl:text>'</xsl:text>
        </xsl:for-each>
        
        <!-- End opening tag -->
        <xsl:text>&gt;</xsl:text>
        
        <!-- Content (child elements, text nodes, and PIs) -->
        <xsl:apply-templates select="node()" mode="verbatim">
            <xsl:with-param name="indent" select="concat($indent, $indent-increment)"/>
        </xsl:apply-templates>
        
        <xsl:if test="*">
            <xsl:value-of select="$indent"/>
        </xsl:if>
        
        <!-- Closing tag -->
        <xsl:text>&lt;/</xsl:text>
        <xsl:value-of select="name()"/>
        <xsl:text>&gt;</xsl:text>
    </xsl:template>
    
    <!--
        Need to add priority to overwrite default 
        template (with mode #add) in the commons module
    -->
    <xsl:template match="text()" mode="verbatim" priority="0.1">
        <xsl:call-template name="verbatim-xml">
            <xsl:with-param name="text" select="."/>
        </xsl:call-template>
    </xsl:template>
    
    <xsl:template match="processing-instruction()" mode="verbatim">
        <xsl:text>&lt;?</xsl:text>
        <xsl:value-of select="name()"/>
        <xsl:text> </xsl:text>
        <xsl:call-template name="verbatim-xml">
            <xsl:with-param name="text" select="."/>
        </xsl:call-template>
        <xsl:text>?&gt;</xsl:text>
    </xsl:template>
    
    <xsl:template name="verbatim-xml">
        <xsl:param name="text"/>
        <xsl:if test="$text != ''">
            <xsl:variable name="head" select="substring($text, 1, 1)"/>
            <xsl:variable name="tail" select="substring($text, 2)"/>
            <xsl:choose>
                <xsl:when test="$head = '&amp;'">&amp;amp;</xsl:when>
                <xsl:when test="$head = '&lt;'">&amp;lt;</xsl:when>
                <xsl:when test="$head = '&gt;'">&amp;gt;</xsl:when>
                <xsl:when test="$head = '&#34;'">&amp;quot;</xsl:when>
                <xsl:when test="$head = &#34;'&#34;">&amp;apos;</xsl:when>
                <xsl:otherwise><xsl:value-of select="$head"/></xsl:otherwise>
            </xsl:choose>
            <xsl:call-template name="verbatim-xml">
                <xsl:with-param name="text" select="$tail"/>
            </xsl:call-template>
        </xsl:if>
    </xsl:template>

</xsl:stylesheet>
