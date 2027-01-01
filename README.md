# ![ChRIS logo](https://raw.githubusercontent.com/FNNDSC/ChRIS_ultron_backEnd/master/docs/assets/logo_chris.png) miniChRIS

[![CI badge](https://github.com/FNNDSC/miniChRIS-docker/workflows/CI/badge.svg)](https://github.com/FNNDSC/miniChRIS-docker/actions?query=workflow%3ACI)
[![MIT license](https://img.shields.io/github/license/FNNDSC/miniChRIS-docker)](LICENSE)

## What this is

[_ChRIS_](https://chrisproject.org) is an open-source system for running analysis programs, called _plugins_, over data. You upload files, choose a plugin, and _ChRIS_ runs it in a container, keeps the results, and records how each result was made. It grew up in medical imaging, but a plugin can compute anything.

miniChRIS is a complete _ChRIS_ that runs on one computer. One command starts the server, its database, the service that runs plugins, and a web interface, all as containers, in Docker or Podman.

## Why it exists

A _ChRIS_ is not one program. It is about a dozen cooperating services: a server, a database, a queue, workers, something to run the plugins, something to look at the results. Setting those up one by one is a lot to ask of someone who only wants to know what _ChRIS_ is, or whether their plugin works in it.

miniChRIS removes that step. It aspires to be the shortest path from nothing to a real, working _ChRIS_: clone, run one script, log in. The versions are known to work together, everything is configured, and a few plugins are already installed.

It serves three kinds of people:

- **You are curious about _ChRIS_.** Run it on your own computer, look around, and delete it when you are done.
- **You are writing a plugin.** Test it in a real _ChRIS_ before anyone else sees it.
- **You are writing software that talks to _ChRIS_.** Use miniChRIS as a single step in GitHub Actions, and test against the real thing.

> [!CAUTION]
> miniChRIS is for demonstration and testing only. Its passwords are published in this repository, and several of its ports, including the _ChRIS_ server's, can be reached from your network. Do not put real patient data in it. To run _ChRIS_ in production, use the [Helm chart](https://chrisproject.org/docs/run/helm).

## How to use it

You need git and Docker, with Docker Compose 2.6 or later. `docker compose version` prints the version you have. Podman works too: see [Use Podman](docs/how-to.adoc#use-podman).

### 1. Start it

```shell
git clone https://github.com/FNNDSC/miniChRIS-docker.git
cd miniChRIS-docker
./minichris.sh
```

The first start downloads several gigabytes of container images, so its length depends on your connection. Later starts take under a minute. When it is done, the last line is:

```
miniChRIS is ready: open http://localhost:4180 and log in as chris, password chris1234
```

### 2. Log in

Open http://localhost:4180 and log in with the user name `chris` and the password `chris1234`:

![The login page](docs/images/login.png)

You then see the dashboard of `ARGUS`, the web interface of _ChRIS_:

![The ARGUS dashboard](docs/images/dashboard.png)

The look is inspired by LCARS, the computer screens of _Star Trek_. It is a working design and not a decorative skin: the colored blocks are the controls. They are the menu, the headings and the buttons, and they show where you are. The [tutorial](docs/tutorial.adoc#the-look-of-argus) explains how to read them, and shows `PHAROS`, a second look.

### 3. Run a plugin

On the dashboard, find the tile named **FILES** and press **uploads** in it. Your files open, with a menu on the left. Press **CONSOLE** in that menu. The console is a command line inside _ChRIS_: its files are the files stored in _ChRIS_, not the ones on your computer. List the installed plugins:

```shell
ls /bin
```

```
pl-dircopy-v3.0.0            pl-simpledsapp-v2.1.5
pl-topologicalcopy-v2.0.0    pl-tsdircopy-v2.0.0
pl-unstack-folders-v1.0.0
```

The [tutorial](docs/tutorial.adoc) continues from here: it uploads a file, runs one of these plugins on it, finds the result, and then adds a plugin of your own. It takes about fifteen minutes.

If you prefer your own terminal to a browser, `chell` gives you the same command line there. See [Log in from a terminal](docs/how-to.adoc#log-in-from-a-terminal).

### 4. Stop it

```shell
./unmake.sh
```

This removes the containers **and all the data** in this miniChRIS: users, uploaded files and results. To stop it and keep the data, see [Stop without losing data](docs/how-to.adoc#stop-without-losing-data).

## Addresses and logins

| What | Address | User name | Password |
|---|---|---|---|
| `ARGUS`, the web interface | http://localhost:4180 | `chris` | `chris1234` |
| The _ChRIS_ API | http://localhost:8000/api/v1/ | `chris` | `chris1234` |
| Administration pages | http://localhost:8000/chris-admin/ | `chris` | `chris1234` |
| Orthanc, a small PACS ([optional](docs/how-to.adoc#use-the-pacs-services)) | http://localhost:8042 | none | none |

## In GitHub Actions

This repository is also a GitHub Action. It starts a _ChRIS_ for the rest of the job, and removes it when the job ends:

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: FNNDSC/miniChRIS-docker@master
        with:
          plugins: |
            ghcr.io/fnndsc/pl-re-sub:1.1.1
      - run: curl -u chris:chris1234 http://localhost:8000/api/v1/
```

[Use miniChRIS in GitHub Actions](docs/how-to.adoc#use-minichris-in-github-actions) explains the inputs.

## Documentation

- [Tutorial](docs/tutorial.adoc): upload a file, run a plugin on it, and add a plugin of your own.
- [Concepts](docs/concepts.adoc): what each container does, what happens when a plugin runs, and where files are kept.
- [How to](docs/how-to.adoc): instructions for single tasks, such as adding plugins, using the PACS services, reaching miniChRIS from another computer, and upgrading.
- [Troubleshooting](docs/troubleshooting.adoc): error messages, with their causes and fixes.

## Acknowledgements

miniChRIS was created by Jennings Zhang, its original author. Subsequent work is by Rudolph Pienaar.

To cite miniChRIS, use [`CITATION.cff`](CITATION.cff), or **Cite this repository** on its GitHub page.
