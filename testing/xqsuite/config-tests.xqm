xquery version "3.1";

module namespace configt = "http://weber-gesamtausgabe.de/xqsuite/config-tests";

declare namespace test = "http://exist-db.org/xquery/xqsuite";
declare namespace xmldb = "http://exist-db.org/xquery/xmldb";

import module namespace config = "http://xquery.weber-gesamtausgabe.de/modules/config" at "xmldb:exist:///db/apps/WeGA-WebApp/modules/config.xqm";

(: 
    Since config:set-openapi-option modifies the actual openapi.json file in the DB,
    we use setup/teardown and create a temporary file at `$config:tmp-collection-path`.
:)

declare variable $configt:openapi-filename := 'openapi_test.json';
declare variable $configt:openapi-config-path := $config:tmp-collection-path || '/' || $configt:openapi-filename;

declare %test:setUp
function configt:setup() {
    xmldb:store($config:tmp-collection-path, $configt:openapi-filename, '{"swagger": "2.0", "info": {"title": "Test API"}, "paths": {}}', 'application/json')
};

declare %test:tearDown
function configt:teardown() {
    (: In a real scenario, we would restore a backup of the original openapi.json here.
       For these tests, we just leave the dummy version or let the build process restore it. :)
    xmldb:remove($config:tmp-collection-path, $configt:openapi-filename)
};

declare
    %test:args('testKey', 'testValue')
    %test:assertEquals('testValue')
    %test:args('testKey', '"testValueJsonString"')
    %test:assertEquals('testValueJsonString')
    %test:args('testKey', '"[1,2]"')
    %test:assertEquals('[1,2]')
    %test:args('testKey', 'NULL')
    %test:assertEquals('NULL')
    %test:args('testKey', 'null')
    %test:assertEmpty
    %test:arg('key', 'testKey')
    %test:arg('value')
    %test:assertEmpty
    function configt:test-set-openapi-option-simple($key as xs:string*, $value as item()?) {
        config:set-openapi-option($key, $value, $configt:openapi-config-path)
    };

declare
    %test:arg('key', 'nested', 'key')
    %test:arg('value', 'nestedValue')
    %test:assertEquals('nestedValue')
    function configt:test-set-openapi-option-nested($key as xs:string*, $value as item()?) {
        config:set-openapi-option($key, $value, $configt:openapi-config-path)
    };

declare
    %test:args('jsonArray', '["a", "b", "c"]')
    %test:assertEquals("3")
    function configt:test-set-openapi-option-json-string($key as xs:string*, $value as item()?) {
        config:set-openapi-option($key, $value, $configt:openapi-config-path) => array:size()
    };

declare
    %test:args('jsonMap', '{"foo": "bar"}')
    %test:assertTrue
    function configt:test-set-openapi-option-json-map($key as xs:string*, $value as item()?) {
        config:set-openapi-option($key, $value, $configt:openapi-config-path) instance of map(*)
    };

declare
    %test:arg('key', 'invalidJson')
    %test:arg('value', '{"foo": "bar"') (: Missing closing brace :)
    %test:assertEquals('{"foo": "bar"')
    function configt:test-set-openapi-option-invalid-json($key as xs:string*, $value as item()?) {
        (: If parse-json fails, it should fall back to returning the string itself :)
        config:set-openapi-option($key, $value, $configt:openapi-config-path)
    };
