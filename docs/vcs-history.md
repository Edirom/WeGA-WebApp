---
title: VCS History
nav_order: 2
---

# VCS History File

The WeGA WebApp depends on a data package that provides the TEI and MEI data to 
display by the WeGA WebApp.
This data is usually stored in a dedicated repository and is versioned using a 
version control system (VCS) like Git or Subversion (SVN).

The WeGA WebApp does not use any VCS bindings directly but relies on the data 
package to provide the latest version information (its author, commit hash or 
revision and dateTime) of every TEI/MEI file within the data package.
This information needs to be provided by the "VCS history file" which has 
the following structure:

```xml
<dictionary xml:id="vcsHistory" head="46783" dateTime="2026-11-26T18:17:13.796731Z">
    <entry xml:id="A050108" author="Max Mustermann" commit="44466" dateTime="2026-03-24T17:31:40.583579Z">/trunk/news/A0501xx/A050108.xml</entry>
    <entry xml:id="A009637" author="Max Mustermann" commit="44468" dateTime="2026-03-24T18:35:30.444655Z">/trunk/persons/A0096xx/A009637.xml</entry>
    <entry xml:id="A033414" author="Jane Doe" commit="43619" dateTime="2025-11-17T10:58:06.470376Z">/trunk/writings/A0334xx/A033414.xml</entry>
    <entry xml:id="A001200" author="Jane Doe" commit="43618" dateTime="2025-11-17T09:36:18.203382Z">/trunk/persons/A0012xx/A001200.xml</entry>
    <!-- ... -->
</dictionary>
```

* The `head` attribute of the `<dictionary>` element contains the latest commit 
  hash or revision of the data package.
* The `dateTime` attribute of the `<dictionary>` element contains the date and 
  time of the latest commit or revision of the data package.
* The `<entry>` elements contain the following attributes:
  * `xml:id`: The ID of the file in the data package.
  * `author`: The author of the latest commit or revision of the file.
  * `commit`: The commit hash or revision of the latest commit or revision of 
    the file.
  * `dateTime`: The date and time of the latest commit or revision of the file.

The VCS history file should be provided with the data package and should be 
updated whenever the data package is updated.
Its location within the eXist database must be specified in the 
`vcsHistoryFile` property of the `catalogues/options.xml` file of the WeGA 
Webapp.
Make sure that the WeGA-WebApp has read access to the VCS history file in the 
eXist database. 
