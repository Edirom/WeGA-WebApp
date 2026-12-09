xquery version "3.1";

(:~
 : Functional unit tests for the external-request module (see issue #787).
 :
 : These tests make live requests to external services (Wikipedia, Wikidata,
 : GeoNames, BEACON, DNB, VIAF) and are therefore *not* part of the default
 : `ant test` suite; invoke them via `ant test-external` instead.
 :
 : Assertions are deliberately structural (not content-based) so that upstream
 : data changes don't break them — only service outages do.
 :)
module namespace ert = "http://weber-gesamtausgabe.de/xqsuite/external-requests-tests";

declare namespace test = "http://exist-db.org/xquery/xqsuite";
declare namespace tei = "http://www.tei-c.org/ns/1.0";
declare namespace xhtml = "http://www.w3.org/1999/xhtml";
declare namespace rdf = "http://www.w3.org/1999/02/22-rdf-syntax-ns#";
declare namespace sr = "http://www.w3.org/2005/sparql-results#";
declare namespace gn = "http://www.geonames.org/ontology#";

import module namespace er = "http://xquery.weber-gesamtausgabe.de/modules/external-requests" at "xmldb:exist:///db/apps/WeGA-WebApp/modules/external-requests.xqm";

declare variable $ert:weber-gnd := '118629662';
(: GeoNames ID of Schloss Wolfsberg, cf. testing/urls/places.txt (A130295) :)
declare variable $ert:geonames-id := '2657958';

(:~
 : BEACON lookups resolve a GND to an external resource URI
 :)
declare
    %test:args('118629662')
    %test:assertTrue
    function ert:test-lookup-gnd-from-beaconProvider($gnd as xs:string) as xs:boolean {
        exists(er:lookup-gnd-from-beaconProvider('adbBeacon', $gnd))
};

(:~
 : Wikipedia article URLs are constructed from authority IDs via Wikidata
 :)
declare
    %test:args('118629662')
    %test:assertTrue
    function ert:test-wikipedia-article-url($gnd as xs:string) as xs:boolean {
        count(er:wikipedia-article-url(<tei:idno type="gnd">{$gnd}</tei:idno>, 'de')) ge 1
};

(:~
 : Wikipedia articles are fetched and provide the expected map structure
 :)
declare
    %test:args('118629662')
    %test:assertTrue
    function ert:test-wikipedia-article($gnd as xs:string) as xs:boolean {
        let $article := (er:wikipedia-article-url(<tei:idno type="gnd">{$gnd}</tei:idno>, 'de') => er:wikipedia-article('de'))[1]
        return
            exists($article)
            and exists($article?wikiContent//xhtml:h1)
            and exists($article?wikiUrl)
};

(:~
 : The Wikidata API returns bindings for a given authority ID
 :)
declare
    %test:args('118629662')
    %test:assertTrue
    function ert:test-grab-external-resource-wikidata($gnd as xs:string) as xs:boolean {
        exists(er:grab-external-resource-wikidata($gnd, 'gnd')//sr:binding)
};

(:~
 : GeoNames resources are retrieved as RDF
 :)
declare
    %test:args('2657958')
    %test:assertTrue
    function ert:test-grabExternalResource-geonames($geonames-id as xs:string) as xs:boolean {
        exists(er:grabExternalResource('geonames', $geonames-id, ())//gn:Feature)
};

(:~
 : DNB (GND) resources are retrieved as RDF
 :)
declare
    %test:args('118629662')
    %test:assertTrue
    function ert:test-grabExternalResource-dnb($gnd as xs:string) as xs:boolean {
        exists(er:grabExternalResource('dnb', $gnd, ())//rdf:RDF)
};

(:~
 : Authority IDs translate forth and back via Wikidata
 :)
declare
    %test:args('118629662')
    %test:assertTrue
    function ert:test-gnd2viaf-roundtrip($gnd as xs:string) as xs:boolean {
        let $viaf := er:gnd2viaf($gnd)[1]
        return
            exists($viaf)
            and $gnd = er:viaf2gnd($viaf)
};
