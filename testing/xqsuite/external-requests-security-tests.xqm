xquery version "3.1";

(:~
 : Security tests for the privileged outbound HTTP helper.
 :)
module namespace erst = "http://weber-gesamtausgabe.de/xqsuite/external-requests-security-tests";

declare namespace test = "http://exist-db.org/xquery/xqsuite";
declare namespace wega = "http://www.weber-gesamtausgabe.de";
declare namespace er = "http://xquery.weber-gesamtausgabe.de/modules/external-requests";

import module namespace er-module = "http://xquery.weber-gesamtausgabe.de/modules/external-requests" at "../../modules/external-requests.xqm";

(:~
 : The ordinary external-request path succeeds for an allowlisted provider.
 :
 : @return true if the privileged helper returns the expected wrapper
 :)
declare
    %test:args('https://www.wikidata.org/wiki/Special:EntityData/Q42.rdf') %test:assertTrue
    %test:args('https://heise.de') %test:assertFalse
    function erst:test-http-get-allowed-host($uri as xs:string) as xs:boolean {
        let $response := er-module:http-get(xs:anyURI($uri))
        return exists($response/er:response/@statusCode)
};

(:~
 : A destination outside the configured host list must be rejected before any request.
 :
 : @return true if the helper rejects the destination
 :)
declare
    %test:args('https://example.invalid/') %test:assertTrue
    %test:args('https://www.wikidata.org/wiki/Special:EntityData/Q42.rdf') %test:assertFalse
    function erst:test-http-get-rejects-unlisted-host($uri as xs:string) as xs:boolean {
        let $result := er-module:http-get(xs:anyURI($uri))
        return empty($result/er:response/@statusCode)
};

(:~
 : A non-default port on an allowlisted host must not be accepted.
 :
 : @return true if the helper rejects the URL
 :)
declare
    %test:args('https://www.wikidata.org:444/') %test:assertTrue
    %test:args('https://www.wikidata.org:443/') %test:assertFalse
    function erst:test-http-get-rejects-unapproved-port($uri as xs:string) as xs:boolean {
        let $response := er-module:http-get(xs:anyURI($uri))
        return empty($response/er:response/@statusCode)
};

(:~
 : tools.wmflabs.org redirects to zoomviewer.toolforge.org, which is not on the allowlist.
 : Verify that the response is the original redirect and not a fetched destination.
 :
 : @return true if the redirect response from the approved source is returned unchanged
 :)
declare
    %test:assertTrue
    function erst:test-http-get-does-not-follow-unlisted-redirect() as xs:boolean {
        let $response := er-module:http-get(xs:anyURI('https://tools.wmflabs.org/zoomviewer/proxy.php?iiif=Example/info.json'))
        let $status := string($response/er:response/@statusCode)
        let $location := string($response/er:response/er:headers/er:header[lower-case(@name) = 'location']/@value)
        return $status = '308' and contains($location, 'zoomviewer.toolforge.org')
};
