# Notifwarrior - Taskwarrior Notitifations

## Introduction

Notifwarrior is a summary notification application for [taskwarrior](https://taskwarrior.org/). It's goal is to provide
user updates on its pending tasks for the day, completed tasks for the previous day or any other kind of configurations.

Written in common lisp, it is a learning project enabling me to learn and navigate the language.

The project born from a personal desired to have my daily tasks sent to me in the morning over appropriated channels for
contextualization of my workday. This is the first goal: having an application capable of fetching pending tasks from
local taskwarrior installation and notify me with a daily summary (both email and [NTFY](https://docs.ntfy.sh/)).

This project is currently under heavy development. Refer to the [To-Do](./TODO.md) section to know what is being worked on
at the moment.

## Running

### Development 

As this is a common lisp application, the following packages are required for it to work:

- [sbcl](https://www.sbcl.org) - the compiler;
- [quicklisp](https://www.quicklisp.org/beta/) - the common lisp library manager.

Having the proper setup, the application will install the required packages and run if used the following command:

```lisp
sbcl --load run.lisp
```

For easiness of development, a `nix flake` is supplied with the proper development setup (quicklisp is still required to
be installed manually).

### Production

We provide two ways of running in production:

- Running the binary on the local machine;
- Running in a container, whose definition is also supplied.

To run the binary, it first need to be built. This can also be done either:

- From the provided docker definition, by running `make` in the root of the repository;
- Having the development setup deployed, running the `sbcl --load build.lisp` from the root of the repository.

To run from a docker container, simply run the `make docker-run` at the root of the repository. This builds and run a
container with:

- `notifwarrior` binary;
- `taskwarrior` version 3.4.1 built;
- A simple `taskrc` mounted to the container (located at `docker/container-config`);
- Host `$HOME/.task` mounted to the container with the task list.

A configuration file for `notifwarrior` needs to be added at the `docker/container-config/config.json` to be used
inside the container.

## Configuration

> TODO

Refer to `config.example.json` and make it yours as `config.json`.
