xquery version "3.1";

declare namespace output="http://www.w3.org/2010/xslt-xquery-serialization";

(: the following line must be added to each of the modules that include unit tests :)
import module namespace test="http://exist-db.org/xquery/xqsuite" at "resource:org/exist/xquery/lib/xqsuite/xqsuite.xql";

(:~
 : Runs *only* the functional tests for external requests (cf. issue #787).
 : These tests call live external services and are therefore kept out of
 : run-unit-tests.xql so the default `ant test` suite stays deterministic.
 : Invoked by the `test-external` Ant target.
 :)
import module namespace ert="http://weber-gesamtausgabe.de/xqsuite/external-requests-tests" at "external-requests-tests.xqm";
import module namespace erst="http://weber-gesamtausgabe.de/xqsuite/external-requests-security-tests" at "external-requests-security-tests.xqm";

declare option output:method "xml";
declare option output:media-type "application/xml";
declare option output:indent "yes";

(: the test:suite() function will run all the test-annotated functions in the module whose namespace URI you provide :)
test:suite((
    util:list-functions("http://weber-gesamtausgabe.de/xqsuite/external-requests-tests"),
    util:list-functions("http://weber-gesamtausgabe.de/xqsuite/external-requests-security-tests")
))
