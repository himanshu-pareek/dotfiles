# Emacs - Gradle Runner

This is created primarily to run java / kotlin tests in a gradle project.

## Setup

Place `gradle-test-runner.el` file somewhere on your `load-path` and add `(require 'gradle-test-runner)` to your `init.el`, or just *eval-buffer* this file directly.

## Usage

1. `C-c t t`: run the `@Test` method under point, or the whole class if point isn't inside a test method
2. `C-u C-c t t`: Force whole-class run even inside a test method
