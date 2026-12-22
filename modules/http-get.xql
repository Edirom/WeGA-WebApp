xquery version "3.1" encoding "UTF-8";

(:~
 : Perform an approved outbound HTTP GET request.
 : This stored query receives the configured network-access setgid permission during installation.
 : Keep it small and do not add request-controlled code or request options here.
 :)
declare namespace er="http://xquery.weber-gesamtausgabe.de/modules/external-requests";
declare namespace expath="http://expath.org/ns/pkg";
declare namespace fn="http://www.w3.org/2005/xpath-functions";
declare namespace system="http://exist-db.org/xquery/system";
declare namespace wega="http://www.weber-gesamtausgabe.de";

import module namespace http="http://expath.org/ns/http-client";

declare variable $url as xs:anyURI external;

(:~
 : This variable is modeled after the variable `$config:app-root` in modules/config.xqm, 
 : but is not imported here to keep this helper XQuery’s privileged dependency surface small.
 :)
declare variable $local:app-root as xs:string :=
    let $raw-path := replace(system:get-module-load-path(), '/null/', '//')
    let $module-path :=
        if(starts-with($raw-path, 'xmldb:exist://')) then
            if(starts-with($raw-path, 'xmldb:exist://embedded-eXist-server')) then substring($raw-path, 36)
            else if(contains($raw-path, '/xmlrpc/')) then substring-after($raw-path, '/xmlrpc')
            else substring($raw-path, 15)
        else $raw-path
    return substring-before($module-path, '/modules');

declare variable $local:allowed-hosts as xs:string* := tokenize(
    normalize-space(doc($local:app-root || '/catalogues/options.xml')//entry[@xml:id = 'externalRequestHosts']),
    '\s+'
);
declare variable $local:user-agent as xs:string :=
    'WeGA-WebApp/' || string(doc($local:app-root || '/expath-pkg.xml')/expath:package/@version);

(:~
 : Checks that the URL uses HTTP(S) and a host explicitly present in the application's allowlist.
 : Wildcard entries can be written as *.example.org and match subdomains, not the base host.
 :
 : @param $uri the destination URI to validate
 : @return true if the URI is an approved destination
 :)
declare %private function local:is-approved-url($uri as xs:anyURI) as xs:boolean {
    let $value := string($uri)
    let $parts := analyze-string($value, '^https?://([^/:?#@]+)(:[0-9]+)?([/?#].*)?$', 'i')/fn:match
    let $host := lower-case(string($parts/fn:group[@nr = '1']))
    let $port := substring(string($parts/fn:group[@nr = '2']), 2)
    return
        exists($parts)
        and ($port = '' or ($port = '80' and starts-with(lower-case($value), 'http://')) or ($port = '443' and starts-with(lower-case($value), 'https://')))
        and (some $allowed-host in $local:allowed-hosts satisfies
            if(starts-with($allowed-host, '*.'))
            then ends-with($host, substring($allowed-host, 2)) and $host ne substring($allowed-host, 3)
            else $host eq lower-case($allowed-host))
};

(:~
 : Send the request, following only redirects whose destination remains on the allowlist.
 :
 : @param $uri the destination URI to request
 : @param $redirects-left the number of redirects still permitted
 : @return the final EXPath HTTP response sequence
 :)
declare %private function local:send-request($uri as xs:anyURI, $redirects-left as xs:integer) as item()* {
    if(not(local:is-approved-url($uri))) then
        error(QName('http://xquery.weber-gesamtausgabe.de/modules/network', 'DISALLOWED_URL'), 'Outbound URL is not on the configured allowlist: ' || $uri)
    else
        let $request :=
            <http:request href="{$uri}" method="get" timeout="3" follow-redirect="false">
                <http:header name="Connection" value="close"/>
                <http:header name="User-Agent" value="{$local:user-agent}"/>
            </http:request>
        let $response := http:send-request($request)
        let $status := string($response[1]/@status)
        let $location := string(($response[1]//http:header[lower-case(@name) = 'location']/@value)[1])
        return
            if(matches($status, '^3\d\d$') and $location ne '' and $redirects-left gt 0) then
                let $redirect-uri := xs:anyURI(resolve-uri($location, $uri))
                return
                    if(local:is-approved-url($redirect-uri)) then
                        local:send-request($redirect-uri, $redirects-left - 1)
                    else $response
            else $response
};

let $response := local:send-request($url, 5)
let $status-code := $response[1]/data(@status)
return
    <wega:externalResource date="{current-date()}">
        <er:response statusCode="{$status-code}">
            <er:headers>{
                for $header in $response[1]//http:header
                return element er:header {$header/@*}
            }</er:headers>
            <er:body mimetype="{$response[1]//http:body/data(@media-type)}">
                {$response[2]}
            </er:body>
        </er:response>
    </wega:externalResource>
