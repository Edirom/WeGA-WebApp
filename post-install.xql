xquery version "3.1";

import module namespace xdb="http://exist-db.org/xquery/xmldb";
import module namespace sm="http://exist-db.org/xquery/securitymanager";
import module namespace system="http://exist-db.org/xquery/system";
(: need to import core module here for logging in config module :)
import module namespace core="http://xquery.weber-gesamtausgabe.de/modules/core" at "modules/core.xqm";
import module namespace config="http://xquery.weber-gesamtausgabe.de/modules/config" at "modules/config.xqm";

(: The following external variables are set by the repo:deploy function :)

(: file path pointing to the exist installation directory :)
declare variable $home external;
(: path to the directory containing the unpacked .xar package :)
declare variable $dir external;
(: the target collection into which the app is deployed :)
declare variable $target external;

declare function local:is-exist-6-4-2-or-later() as xs:boolean {
    let $version :=
        for $part in tokenize(replace(system:get-version(), '[^0-9.].*$', ''), '\.')
        return xs:integer($part)
    return
        $version[1] gt 6
        or ($version[1] = 6 and $version[2] gt 4)
        or ($version[1] = 6 and $version[2] = 4 and $version[3] ge 2)
};

declare function local:mkcol-recursive($collection, $components) {
    if (exists($components)) then
        let $newColl := concat($collection, "/", $components[1])
        return (
            xdb:create-collection($collection, $components[1]),
            local:mkcol-recursive($newColl, subsequence($components, 2))
        )
    else
        ()
};

declare function local:set-options() as item()* {
    for $opt in available-environment-variables()[starts-with(., 'WEGA_WEBAPP_')]
    return
        if(starts-with($opt, 'WEGA_WEBAPP_OPENAPI_'))
        then config:set-openapi-option(substring($opt, 21), string(environment-variable($opt)))
        else config:set-option(substring($opt, 13), string(environment-variable($opt)))
};

(: Helper function to recursively create a collection hierarchy. :)
declare function local:mkcol($collection, $path) {
    local:mkcol-recursive($collection, tokenize($path, "/"))
};

(: create tmp collection for caching all sorts of downloaded files :)
sm:chown(xs:anyURI(xdb:create-collection($target, 'tmp')), 'guest'),

(: create a logs collection for upload of ANT logs (only needed for development) :)
sm:chown(xs:anyURI(xdb:create-collection(concat($target, '/tmp'), 'logs')), 'guest'),

(: set options passed as environment variables :)
local:set-options(),

(: apply the least-privilege outbound network permission on eXist-db 6.4.2+ :)
if(local:is-exist-6-4-2-or-later()) then
    let $group-option := 'WEGA_WEBAPP_networkAccessGroup'
    let $network-group :=
        if($group-option = available-environment-variables()) then environment-variable($group-option)
        else string(doc($target || '/catalogues/options.xml')//entry[@xml:id = 'networkAccessGroup'])
    let $network-query := xs:anyURI($target || '/modules/http-get.xql')
    return
        if(not(sm:group-exists($network-group))) then
            error(QName('http://xquery.weber-gesamtausgabe.de/modules/network', 'MISSING_NETWORK_GROUP'), 'The configured network-access group "' || $network-group || '" does not exist. eXist-db 6.4.2 creates system-network by default; please install the configured group before deploying WeGA-WebApp.')
        else if(not(sm:has-access($network-query, 'r'))) then
            error(QName('http://xquery.weber-gesamtausgabe.de/modules/network', 'UNSAFE_NETWORK_QUERY'), 'The network query is not readable. Cannot grant its network permission.')
        else (
            sm:chgrp($network-query, $network-group),
            sm:chmod($network-query, 'rwxr-sr-x'),
            if(not(sm:has-access($network-query, 'r'))) then
                error(QName('http://xquery.weber-gesamtausgabe.de/modules/network', 'NETWORK_QUERY_NOT_READABLE'), 'The network query is not readable after applying permissions.')
            else ()
        )
else (),

(: store the collection configuration :)
local:mkcol("/db/system/config", $target), 
xdb:store-files-from-pattern(concat("/system/config", $target), concat($dir, '/indices'), "**/*.xconf", (), true()),
xdb:reindex($target)
