// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/styles/icons/ulido_icons.dart";

abstract class UIIcons {
  static const offline = Icons.cloud_off;
  static const online = Icons.language;
  static const server = Icons.dns_outlined;
  static const account = Icons.person;
  static const login = Icons.login;
  static const ascending = Icons.arrow_upward;
  static const descending = Icons.arrow_downward;
  static const checkedBox = UlidoIcons.checkedBox;
  static const uncheckedBox = UlidoIcons.uncheckedBox;
  static const bullet = UlidoIcons.bullet;

  static const import = UlidoIcons.import;
  static const export = UlidoIcons.export;
  static const add = Icons.add;
  static const rename = UlidoIcons.rename;
  static const edit = Icons.edit;
  static const delete = UlidoIcons.delete;
  static const search = Icons.search;
  static const order = Icons.sort;

  static const visible = Icons.visibility;
  static const hidden = Icons.visibility_off;
  static const clear = Icons.clear;

  static const about = Icons.info_outline;
  static const sourceCode = Icons.code;
  static const copy = Icons.copy;
  static const copied = Icons.check;
  static const licenses = Icons.description_outlined;

  static const back = Icons.arrow_back;
  static const menu = Icons.menu;

  static const checklist = UlidoIcons.checklist;
  static const numberedList = UlidoIcons.numberedList;
  static const bulletList = UlidoIcons.bulletList;
}
