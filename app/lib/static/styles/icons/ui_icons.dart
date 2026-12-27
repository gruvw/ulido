import "package:material_ui/material_ui.dart";
import "package:ulido/static/styles/icons/ulido_icons.dart";

abstract class UIIcons {
  // Status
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

  // Actions
  static const import = UlidoIcons.import;
  static const export = UlidoIcons.export;
  static const add = Icons.add;
  static const rename = UlidoIcons.rename;
  static const edit = Icons.edit;
  static const delete = UlidoIcons.delete;
  static const search = Icons.search;
  static const order = Icons.sort;

  // Input
  static const visible = Icons.visibility;
  static const hidden = Icons.visibility_off;
  static const clear = Icons.clear;

  // Navigation
  static const back = Icons.arrow_back;
  static const menu = Icons.menu;

  // List type
  static const checklist = UlidoIcons.checklist;
  static const numberedList = UlidoIcons.numberedList;
  static const bulletList = UlidoIcons.bulletList;
}
