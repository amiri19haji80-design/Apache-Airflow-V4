@'
"""
Publish interactions_2_0_full.tdsx to Tableau PRD (site CI5) via REST API.
Auth: Personal Access Token. Target: project "Interactions 2.0 (Build)" only.
"""
import getpass
import sys
import uuid
import urllib.error
import urllib.request
import xml.etree.ElementTree as ET
from xml.sax.saxutils import quoteattr

SERVER = "https://tableau.cib.echonet"
SITE = "CI5"
TOKEN_NAME = "tabcmd-i20"
PROJECT = "Interactions 2.0 (Build)"
DS_NAME = "Interactions 2.0"
DB_USER = "CH_DATA_FACTORY_RW"
FILE = r"C:\Users\h95527\tableau_i20\interactions_2_0_full.tdsx"
NS = {"t": "http://tableau.com/api"}


class TableauClient:
    """Thin REST client: sign in, look up project, publish, sign out."""

    def __init__(self, server):
        self.server = server
        self.version = None
        self.auth = None
        self.site_id = None

    def _call(self, method, path, body=None, ctype="application/xml"):
        req = urllib.request.Request(self.server + path, data=body, method=method)
        if body is not None:
            req.add_header("Content-Type", ctype)
        if self.auth:
            req.add_header("X-Tableau-Auth", self.auth)
        try:
            with urllib.request.urlopen(req, timeout=180) as resp:
                data = resp.read()
        except urllib.error.HTTPError as err:
            sys.exit(f"HTTP {err.code} on {method} {path}\n{err.read().decode(errors='replace')}")
        return ET.fromstring(data) if data else None

    def detect_version(self):
        root = self._call("GET", "/api/2.4/serverinfo")
        self.version = root.find(".//t:restApiVersion", NS).text
        print(f"REST API version: {self.version}")

    def sign_in(self, token_secret):
        body = (
            f"<tsRequest><credentials personalAccessTokenName={quoteattr(TOKEN_NAME)} "
            f"personalAccessTokenSecret={quoteattr(token_secret)}>"
            f"<site contentUrl={quoteattr(SITE)}/></credentials></tsRequest>"
        ).encode()
        root = self._call("POST", f"/api/{self.version}/auth/signin", body)
        creds = root.find("t:credentials", NS)
        self.auth = creds.get("token")
        self.site_id = creds.find("t:site", NS).get("id")
        print(f"Signed in to site {SITE}")

    def find_top_level_project(self, name):
        """Return the id of the single top-level project with this exact name."""
        matches, page = [], 1
        while True:
            root = self._call("GET", f"/api/{self.version}/sites/{self.site_id}/projects?pageSize=1000&pageNumber={page}")
            for p in root.findall(".//t:project", NS):
                if p.get("name") == name and not p.get("parentProjectId"):
                    matches.append(p.get("id"))
            total = int(root.find("t:pagination", NS).get("totalAvailable"))
            if page * 1000 >= total:
                break
            page += 1
        if len(matches) != 1:
            sys.exit(f"STOP: expected exactly 1 top-level project named '{name}', found {len(matches)}")
        print(f"Project '{name}' id: {matches[0]}")
        return matches[0]

    def publish(self, project_id, db_password):
        boundary = uuid.uuid4().hex
        payload = (
            f"<tsRequest><datasource name={quoteattr(DS_NAME)}>"
            f"<connectionCredentials name={quoteattr(DB_USER)} password={quoteattr(db_password)} embed=\"true\"/>"
            f"<project id={quoteattr(project_id)}/></datasource></tsRequest>"
        ).encode()
        with open(FILE, "rb") as fh:
            file_bytes = fh.read()
        b = boundary.encode()
        body = (
            b"--" + b + b"\r\nContent-Disposition: name=\"request_payload\"\r\nContent-Type: text/xml\r\n\r\n"
            + payload
            + b"\r\n--" + b + b"\r\nContent-Disposition: name=\"tableau_datasource\"; filename=\"interactions_2_0_full.tdsx\"\r\n"
            + b"Content-Type: application/octet-stream\r\n\r\n"
            + file_bytes
            + b"\r\n--" + b + b"--\r\n"
        )
        path = f"/api/{self.version}/sites/{self.site_id}/datasources?datasourceType=tdsx&overwrite=true"
        root = self._call("POST", path, body, f"multipart/mixed; boundary={boundary}")
        ds = root.find("t:datasource", NS)
        proj = ds.find("t:project", NS)
        print(f"PUBLISHED: name='{ds.get('name')}' id={ds.get('id')} project='{proj.get('name')}' updatedAt={ds.get('updatedAt')}")

    def sign_out(self):
        if self.auth:
            self._call("POST", f"/api/{self.version}/auth/signout", b"")
            print("Signed out")


def main():
    client = TableauClient(SERVER)
    client.detect_version()
    client.sign_in(getpass.getpass("Token secret: "))
    try:
        project_id = client.find_top_level_project(PROJECT)
        print(f"About to publish '{DS_NAME}' into '{PROJECT}' (overwrites only that name in that project).")
        if input("Type YES to publish: ").strip() != "YES":
            sys.exit("Cancelled.")
        client.publish(project_id, getpass.getpass(f"{DB_USER} password: "))
    finally:
        client.sign_out()


if __name__ == "__main__":
    main()
'@ | Set-Content -Path C:\Users\h95527\tableau_i20\publish_i20.py -Encoding UTF8