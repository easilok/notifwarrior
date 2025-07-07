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

As this is a common lisp application, the following packages are required for it to work:

- [sbcl](https://www.sbcl.org) - the compiler;
- [quicklisp](https://www.quicklisp.org/beta/) - the common lisp library manager.

Having the proper setup, the application will install the required packages and run if used the following command:

```lisp
sbcl --load run.lisp
```

For easiness of development, a `nix flake` is supplied with the proper development setup (quicklisp is still required to
be installed manually).

## Configuration

> TODO
