# Working on this module

1. Work in a branch and open a pull request. `main` only takes reviewed changes.
2. `cargo test`, and look at it in the panel with `try.cmd C:\path\to\dotop.exe`. It needs no signature.
3. Do not add crates, write outside the folder of the module, use the network or ask for administrator rights without agreeing it first.
4. Every `unsafe` needs a `SAFETY` comment that says why it is right.
5. Screenshots and tests never have a real serial number, user name or PC name.

## Whose is what you send

With your first pull request, write this in it:

> I wrote these changes, or I have the right to give them. I assign to Exequiel Gualtieri the economic rights over what I send to this repository, for the whole world and for as long as they last, so that he can publish it, change it and license it in any way. Where the law does not allow it, I give him a license with the same reach. I keep the right to be named as the author, and to use my own code elsewhere.

Without that text, a change is not merged. If somebody pays you for the work, or it is not a small change, sign a contract as well.

## A new version

1. Change the version in `Cargo.toml` and `Cargo.lock`, and the texts in `module.json` if they change.
2. Once it is in `main`, push the tag: `git tag v1.1.0`, `git push origin v1.1.0`. GitHub tests it, builds it and publishes the file in this repository.
3. Tell the owner of the catalog. He reviews the changes and signs that file. Until then, dotop does not offer it to anybody.

The signing key is never in this repository, nor in GitHub.
