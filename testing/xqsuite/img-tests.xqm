xquery version "3.1";

module namespace imgt = "http://weber-gesamtausgabe.de/xqsuite/img-tests";

declare namespace test = "http://exist-db.org/xquery/xqsuite";
declare namespace tei="http://www.tei-c.org/ns/1.0";
declare namespace xmldb = "http://exist-db.org/xquery/xmldb";

import module namespace crud="http://xquery.weber-gesamtausgabe.de/modules/crud" at "xmldb:exist:///db/apps/WeGA-WebApp/modules/crud.xqm";
import module namespace img="http://xquery.weber-gesamtausgabe.de/modules/img" at "xmldb:exist:///db/apps/WeGA-WebApp/modules/img.xqm";
import module namespace query="http://xquery.weber-gesamtausgabe.de/modules/query" at "xmldb:exist:///db/apps/WeGA-WebApp/modules/query.xqm";

declare
    %test:args('A040302')    %test:assertXPath("$result?label ='A040302'")
    %test:args('A040302')    %test:assertXPath("$result?sequences?*?canvases?*?label[1] eq 'facs01'")
    %test:args('A040302')    %test:assertXPath("$result?sequences?*?canvases?*?label[2] eq 'facs02'")
    %test:args('A040302')    %test:assertXPath("count($result?sequences?*?canvases?*?label) eq 2")
    %test:args('A040695')    %test:assertXPath("$result?sequences?*?canvases?*?label[1] eq 'page1'")
    %test:args('A040695')    %test:assertXPath("$result?sequences?*?canvases?*?label[5] eq 'page5'")
    %test:args('A040695')    %test:assertXPath("count($result?sequences?*?canvases?*?label) eq 6")
    %test:args('A032913')    %test:assertXPath("$result?attribution ='Abend-Zeitung'")
    %test:args('A032913')    %test:assertXPath("empty($result?sequences?*?canvases?*)")
    %test:args('A042588')    %test:assertError
    function imgt:test-iiif-manifest($id as xs:string) as map(*) {
        let $facs := crud:doc($id)//tei:facsimile[1]
        return
            img:iiif-manifest($facs)
};

(:~
 : Test the iiif-manifest function via a range-index lookup
 : Dedicated test to circumvent https://github.com/eXist-db/exist/issues/6690
 :
 : @param $id the ID of the document to test
 : @return the IIIF manifest as a map
 :)
declare
    %test:args('A040302')    %test:assertXPath("$result?label ='A040302'")
    %test:args('A040302')    %test:assertXPath("$result?sequences?*?canvases?*?label[1] eq 'facs01'")
    %test:args('A040302')    %test:assertXPath("$result?sequences?*?canvases?*?label[2] eq 'facs02'")
    %test:args('A040302')    %test:assertXPath("count($result?sequences?*?canvases?*?label) eq 2")
    %test:args('A040695')    %test:assertXPath("$result?sequences?*?canvases?*?label[1] eq 'page1'")
    %test:args('A040695')    %test:assertXPath("$result?sequences?*?canvases?*?label[5] eq 'page5'")
    %test:args('A040695')    %test:assertXPath("count($result?sequences?*?canvases?*?label) eq 6")
    %test:args('A032913')    %test:assertXPath("$result?attribution ='Abend-Zeitung'")
    %test:args('A032913')    %test:assertXPath("empty($result?sequences?*?canvases?*)")
    %test:args('A042588')    %test:assertError
    function imgt:test-iiif-manifest-range-index($id as xs:string) as map(*) {
        let $facs := query:facsimile(crud:doc($id))[1]
        return
            img:iiif-manifest($facs)
};

declare
    %test:args('A040302')    %test:assertXPath("$result?label[1] eq 'facs01'")
    %test:args('A040302')    %test:assertXPath("$result?label[2] eq 'facs02'")
    %test:args('A040302')    %test:assertXPath("count($result) eq 2")
    %test:args('A040695')    %test:assertXPath("$result?label[1] eq 'page1'")
    %test:args('A040695')    %test:assertXPath("$result?label[5] eq 'page5'")
    %test:args('A040695')    %test:assertXPath("count($result) eq 6")
    %test:args('A042588')    %test:assertEmpty
    function imgt:test-iiif-canvas($id as xs:string) as map(*)* {
        let $graphics := crud:doc($id)//tei:graphic
        return
            $graphics ! img:iiif-canvas(.)
};

(:~
 : Test the iiif-canvas function via a range-index lookup
 : Dedicated test to circumvent https://github.com/eXist-db/exist/issues/6690
 :
 : @param $id the ID of the document to test
 : @return a sequence of IIIF canvas objects
 :)
declare
    %test:args('A040302')    %test:assertXPath("$result?label[1] eq 'facs01'")
    %test:args('A040302')    %test:assertXPath("$result?label[2] eq 'facs02'")
    %test:args('A040302')    %test:assertXPath("count($result) eq 2")
    %test:args('A040695')    %test:assertXPath("$result?label[1] eq 'page1'")
    %test:args('A040695')    %test:assertXPath("$result?label[5] eq 'page5'")
    %test:args('A040695')    %test:assertXPath("count($result) eq 6")
    %test:args('A042588')    %test:assertEmpty
    function imgt:test-iiif-canvas-range-index($id as xs:string) as map(*)* {
        let $graphics := query:facsimile(crud:doc($id))[1]//tei:graphic
        return
            $graphics ! img:iiif-canvas(.)
};
