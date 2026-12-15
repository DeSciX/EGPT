#!/usr/bin/env python3
"""What the framework's tools say of a package's folder, written once.
THE ROOT MODULE of a package is the one `.lean` file at the folder's top that has a folder of its
name beside it (`root_module`); the tools that take a package's folder import it from here."""
import pathlib, sys
def root_module(folder, tool):
    """the package's root module, or the tool stops, naming what it found"""
    folder = pathlib.Path(folder)
    roots = [f.stem for f in folder.glob("*.lean") if (folder / f.stem).is_dir()]
    if len(roots) != 1: sys.exit(f"{tool}: {folder} has no one root module: {roots}")
    return roots[0]
