xquery version "3.1";

module namespace at="http://weber-gesamtausgabe.de/xqsuite/api-tests";

declare namespace test="http://exist-db.org/xquery/xqsuite";

import module namespace api="http://xquery.weber-gesamtausgabe.de/modules/api" at "xmldb:exist:///db/apps/WeGA-WebApp/modules/api.xqm";

declare
    %test:assertEquals("0.2,1.0-draft")
    function at:test-reconciliation-manifest-versions() as xs:string {
        string-join(array:flatten(api:reconciliation-manifest(map {
            'openapi:config': map {
                'servers': array { map { 'url': 'https://weber-gesamtausgabe.de/api/v1' } }
            }
        })?results?versions), ',')
};

declare
    %test:assertEquals(4)
    function at:test-reconciliation-manifest-types() as xs:integer {
        count(api:reconciliation-manifest(map {
            'openapi:config': map {
                'servers': array { map { 'url': 'https://weber-gesamtausgabe.de/api/v1' } }
            }
        })?results?defaultTypes?*)
};

declare
    %test:assertEquals("https://weber-gesamtausgabe.de/{id}")
    function at:test-reconciliation-manifest-view() as xs:string {
        api:reconciliation-manifest(map {
            'openapi:config': map {
                'servers': array { map { 'url': 'https://weber-gesamtausgabe.de/api/v1' } }
            }
        })?results?view?url
};

declare
    %test:assertEquals("A002332")
    function at:test-reconciliation-suggest-entity-id-prefix() as xs:string? {
        api:reconciliation-suggest-entity(map {
            'prefix': 'A002332',
            'openapi:config': map {
                'servers': array { map { 'url': 'https://weber-gesamtausgabe.de/api/v1' } }
            }
        })?results?result?1?id
};

(:~
 :  Legacy v0.2 format tests (OpenRefine compatible)
 :)

declare
    %test:assertEquals("q0")
    function at:test-reconciliation-legacy-queries-id() as xs:string? {
        api:reconciliation-legacy-queries(parse-json('{"q0": {"query": "Weber", "type": "/person"}}'))[1]?id
};

declare
    %test:assertEquals(2)
    function at:test-reconciliation-legacy-queries-conditions() as xs:integer {
        count(api:reconciliation-legacy-queries(parse-json('{"q0": {"query": "Weber", "type": "/person", "properties": [{"pid": "gnd", "v": "118629662"}]}}'))[1]?query?conditions?*)
};

declare
    %test:assertEquals("name")
    function at:test-reconciliation-legacy-queries-query-fallback() as xs:string? {
        (: a legacy query without properties must yield a name condition from the query text :)
        api:reconciliation-legacy-queries(parse-json('{"q0": {"query": "Weber"}}'))[1]?query?conditions?*[1]?matchType
};

declare
    %test:assertEquals("118629662")
    function at:test-reconciliation-legacy-queries-property-value() as xs:string? {
        api:reconciliation-legacy-queries(parse-json('{"q0": {"query": "Weber", "properties": [{"pid": "gnd", "v": ["118629662"]}]}}'))[1]?query?conditions?*[2]?propertyValue?*[1]
};

declare
    %test:assertEquals(400)
    function at:test-reconciliation-legacy-match-invalid-json() as xs:integer {
        api:reconciliation-legacy-match(map {
            'legacy-queries': 'this is not JSON'
        }, map {
            'openapi:config': map {
                'servers': array { map { 'url': 'https://weber-gesamtausgabe.de/api/v1' } }
            }
        })?code
};

declare
    %test:assertEquals(400)
    function at:test-reconciliation-legacy-match-empty-query() as xs:integer {
        api:reconciliation-legacy-match(map {
            'legacy-queries': '{"q0": {}}'
        }, map {
            'openapi:config': map {
                'servers': array { map { 'url': 'https://weber-gesamtausgabe.de/api/v1' } }
            }
        })?code
};

declare
    %test:assertTrue
    function at:test-reconciliation-legacy-match-keyed-by-query-id() as xs:boolean {
        let $result := api:reconciliation-legacy-match(map {
            'legacy-queries': '{"q0": {"query": "Weber", "type": "/person"}, "q1": {"query": "Dresden", "type": "/place"}}'
        }, map {
            'openapi:config': map {
                'servers': array { map { 'url': 'https://weber-gesamtausgabe.de/api/v1' } }
            }
        })
        return
            map:contains($result?results, 'q0')
            and map:contains($result?results, 'q1')
            and $result?results?q0 instance of map(*)
            and $result?results?q0?result instance of array(*)
};
