#!/usr/bin/env python3
"""Builds the fictional home the Siri evaluations talk to. See Tests/UI/SiriEvaluations.md."""

import argparse
import asyncio
import json
import shutil
import sys
import uuid
from pathlib import Path

HERE = Path(__file__).resolve().parent
FIXTURE = HERE.parents[2] / ".github" / "e2e" / "homeassistant"
SERVER_NAME = "Siri Evaluations"
PORT = 8124
CALENDAR = "Family"
TODO_LIST = "todo.shopping_list"

DEMO_DEVICES = [
    ("light", "light_3", "Kitchen Lights", "Kitchen"),
    ("light", "light_1", "Bed Light", "Bedroom"),
    ("climate", "climate_1", "Living Room Thermostat", "Living Room"),
    ("cover", "cover_3", "Living Room Blinds", "Living Room"),
    ("cover", "cover_4", "Garage Door", "Garage"),
    ("light", "light_2", "Ceiling Lights", "Living Room"),
    ("light", "light_4", "Office Lights", "Office"),
    ("light", "light_6", "Entrance Lights", "Entrance"),
    ("cover", "cover_1", "Kitchen Window", "Kitchen"),
]
REQUIRED = DEMO_DEVICES[:5]
CONFIGURED = [
    ("scene.movie_night", "Movie Night", "Living Room"),
    ("script.good_night", "Good Night", "Bedroom"),
    ("automation.vacation_mode", "Vacation Mode", None),
    ("lock.front_door", "Front Door", "Entrance"),
]
TRANSLATIONS = {
    "en": {},
    "pt-BR": {
        "Kitchen Lights": "Luzes da Cozinha",
        "Bed Light": "Luz da Cama",
        "Living Room Thermostat": "Termostato da Sala",
        "Living Room Blinds": "Persianas da Sala",
        "Garage Door": "Porta da Garagem",
        "Ceiling Lights": "Luzes do Teto",
        "Office Lights": "Luzes do Escritório",
        "Entrance Lights": "Luzes da Entrada",
        "Kitchen Window": "Janela da Cozinha",
        "Kitchen": "Cozinha",
        "Bedroom": "Quarto",
        "Living Room": "Sala",
        "Garage": "Garagem",
        "Office": "Escritório",
        "Entrance": "Entrada",
        "Shopping List": "Lista de Compras",
        "Movie Night": "Noite de Cinema",
        "Good Night": "Boa Noite",
        "Vacation Mode": "Modo Férias",
        "Front Door": "Porta da Frente",
        "Family": "Família",
    },
}


def slug(name):
    return name.lower().replace(" ", "_")


def prepare(target):
    if target.exists():
        sys.exit(f"{target} already exists; pick a new directory or delete it first.")
    shutil.copytree(FIXTURE, target)
    shutil.copy(HERE / "configuration.yaml", target / "configuration.yaml")
    http = target / ".storage" / "http"
    stored = json.loads(http.read_text())
    stored["data"].get("stable", stored["data"])["server_port"] = PORT
    http.write_text(json.dumps(stored, indent=2))
    (target / ".storage" / "core.uuid").write_text(json.dumps({
        "version": 1,
        "minor_version": 1,
        "key": "core.uuid",
        "data": {"uuid": uuid.uuid4().hex},
    }, indent=2))
    print(f"Prepared {target}. Start it with: hass --config {target}")


class Home:
    def __init__(self, session, url, language):
        self.session = session
        self.url = url.rstrip("/")
        self.language = language
        self.headers = {}
        self.socket = None
        self.message_id = 0

    async def log_in(self, username, password):
        client = {"client_id": self.url + "/", "redirect_uri": self.url + "/?auth_callback=1"}
        async with self.session.post(
            self.url + "/auth/login_flow", json={**client, "handler": ["homeassistant", None]}
        ) as response:
            flow = await response.json()
        async with self.session.post(
            f"{self.url}/auth/login_flow/{flow['flow_id']}",
            json={"client_id": client["client_id"], "username": username, "password": password},
        ) as response:
            step = await response.json()
        if step.get("type") != "create_entry":
            sys.exit(f"Could not log in to {self.url}: {step.get('errors') or step}")
        async with self.session.post(
            self.url + "/auth/token",
            data={"grant_type": "authorization_code", "code": step["result"], "client_id": client["client_id"]},
        ) as response:
            token = (await response.json())["access_token"]
        self.headers = {"Authorization": f"Bearer {token}"}
        self.socket = await self.session.ws_connect(self.url + "/api/websocket")
        await self.socket.receive_json()
        await self.socket.send_json({"type": "auth", "access_token": token})
        await self.socket.receive_json()

    async def call(self, command, **payload):
        self.message_id += 1
        await self.socket.send_json({"id": self.message_id, "type": command, **payload})
        while True:
            message = await self.socket.receive_json()
            if message.get("id") != self.message_id:
                continue
            if not message.get("success"):
                sys.exit(f"{command} failed: {message.get('error')}")
            return message["result"]

    async def get(self, path):
        async with self.session.get(self.url + path, headers=self.headers) as response:
            return await response.json()

    async def post(self, path, body):
        async with self.session.post(self.url + path, headers=self.headers, json=body) as response:
            return await response.json()

    def translated(self, name):
        return TRANSLATIONS[self.language].get(name, name)

    async def area_ids(self, names):
        existing = {area["name"]: area["area_id"] for area in await self.call("config/area_registry/list")}
        areas = {}
        for name in names:
            spellings = {name} | {words[name] for words in TRANSLATIONS.values() if name in words}
            area_id = next((existing[spelling] for spelling in spellings if spelling in existing), None)
            if area_id is None:
                area_id = (await self.call("config/area_registry/create", name=self.translated(name)))["area_id"]
            elif self.translated(name) not in existing:
                await self.call("config/area_registry/update", area_id=area_id, name=self.translated(name))
            areas[name] = area_id
        return areas

    async def place_demo_devices(self):
        areas = await self.area_ids(sorted({area for *_, area in DEMO_DEVICES}))
        entries = {
            (entry["entity_id"].split(".")[0], entry["unique_id"]): entry
            for entry in await self.call("config/entity_registry/list")
            if entry["platform"] == "demo"
        }
        for domain, unique_id, name, area in DEMO_DEVICES:
            entry = entries.get((domain, unique_id))
            if entry is None:
                sys.exit(f"The demo integration no longer provides {domain} {unique_id} ({name}).")
            if entry["device_id"]:
                await self.call(
                    "config/device_registry/update",
                    device_id=entry["device_id"],
                    name_by_user=self.translated(name),
                    area_id=areas[area],
                )
            changes = {} if entry["device_id"] else {"name": self.translated(name), "area_id": areas[area]}
            if entry["entity_id"] != f"{domain}.{slug(name)}":
                changes["new_entity_id"] = f"{domain}.{slug(name)}"
            if changes:
                await self.call("config/entity_registry/update", entity_id=entry["entity_id"], **changes)
        return areas

    async def add_calendar(self):
        entries = await self.get("/api/config/config_entries/entry?domain=local_calendar")
        if any(entry["title"] == CALENDAR for entry in entries):
            return
        flow = await self.post("/api/config/config_entries/flow", {"handler": "local_calendar"})
        result = await self.post(
            f"/api/config/config_entries/flow/{flow['flow_id']}",
            {"calendar_name": CALENDAR, "import": "create_empty"},
        )
        if result.get("type") != "create_entry":
            sys.exit(f"Could not create the {CALENDAR} calendar: {result}")

    async def place_configured_entities(self, areas):
        for entity_id, name, area in CONFIGURED:
            changes = {"name": self.translated(name)}
            if area:
                changes["area_id"] = areas[area]
            await self.call("config/entity_registry/update", entity_id=entity_id, **changes)

    async def name_lists(self):
        for entity_id, name in ((TODO_LIST, "Shopping List"), (f"calendar.{slug(CALENDAR)}", CALENDAR)):
            await self.call("config/entity_registry/update", entity_id=entity_id, name=self.translated(name))

    async def require_evaluation_server(self):
        for _ in range(60):
            config = await self.get("/api/config")
            if config["state"] == "RUNNING":
                break
            await asyncio.sleep(2)
        else:
            sys.exit(f"{self.url} did not finish starting.")
        if config["location_name"] != SERVER_NAME:
            sys.exit(f"{self.url} is {config['location_name']!r}, not {SERVER_NAME!r}; refusing to change it.")

    async def check(self, areas):
        names = {state["entity_id"]: state["attributes"].get("friendly_name") for state in await self.get("/api/states")}
        registry = {entry["entity_id"]: entry for entry in await self.call("config/entity_registry/list")}
        devices = {device["id"]: device["area_id"] for device in await self.call("config/device_registry/list")}
        expected = [(f"{domain}.{slug(name)}", name, area) for domain, _, name, area in REQUIRED]
        expected += [(TODO_LIST, "Shopping List", None), (f"calendar.{slug(CALENDAR)}", CALENDAR, None)]
        expected += CONFIGURED
        failures = 0
        for entity_id, name, area in expected:
            found = names.get(entity_id)
            entry = registry.get(entity_id, {})
            placed = area is None or areas[area] in (entry.get("area_id"), devices.get(entry.get("device_id")))
            ok = found == self.translated(name) and placed
            failures += not ok
            print(f"{'ok ' if ok else 'BAD'} {entity_id:36} {found!r:28} {area or ''}")
        if failures:
            sys.exit(f"{failures} of the entities the scenarios name are missing or misplaced.")
        print(f"{SERVER_NAME} is ready at {self.url}, named in {self.language}.")


async def provision(url, username, password, language):
    import aiohttp

    async with aiohttp.ClientSession() as session:
        home = Home(session, url, language)
        await home.log_in(username, password)
        await home.require_evaluation_server()
        areas = await home.place_demo_devices()
        await home.place_configured_entities(areas)
        await home.add_calendar()
        await asyncio.sleep(2)
        await home.name_lists()
        await asyncio.sleep(2)
        await home.check(areas)
        await home.socket.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("prepare", help="copy the E2E fixture into a new config directory").add_argument(
        "directory", type=Path
    )
    provisioning = commands.add_parser("provision", help="name, place and add the entities on a running instance")
    provisioning.add_argument("--url", default=f"http://localhost:{PORT}")
    provisioning.add_argument("--username", default="citest")
    provisioning.add_argument("--password", required=True, help="the fixture's password, from .github/e2e/README.md")
    provisioning.add_argument(
        "--language", default="en", choices=sorted(TRANSLATIONS), help="the language the entities are named in"
    )
    arguments = parser.parse_args()
    if arguments.command == "prepare":
        prepare(arguments.directory)
    else:
        asyncio.run(provision(arguments.url, arguments.username, arguments.password, arguments.language))


if __name__ == "__main__":
    main()
