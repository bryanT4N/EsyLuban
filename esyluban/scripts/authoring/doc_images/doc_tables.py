"""Write the tables that the doc screenshots show into a project's DataTables.

    python doc_tables.py PROJECT            every table the screenshots show
    python doc_tables.py PROJECT --bad-int  skills.xlsx with abc in E5, for the error window

PROJECT is a copy of the release package. goods.xlsx references demo.TbItem,
which comes from the package's sample tables.
"""
import sys
from pathlib import Path

import openpyxl


def save(path, sheets):
    """sheets: list of (title, rows, merged ranges)"""
    path.parent.mkdir(parents=True, exist_ok=True)
    wb = openpyxl.Workbook()
    wb.remove(wb.active)
    for title, rows, merges in sheets:
        ws = wb.create_sheet(title)
        for r, row in enumerate(rows, 1):
            for c, value in enumerate(row, 1):
                if value is not None and value != "":
                    ws.cell(row=r, column=c, value=value)
        for merged in merges:
            ws.merge_cells(merged)
    wb.save(path)
    print("wrote", path)


def skills(data_tables, bad_int):
    # writing-tables.md builds exactly this table, step by step.
    max_level_of_ice_arrow = "abc" if bad_int else 3
    rows = [
        ["##export", 'full_name="skill.TbSkill" & read_schema_from_file="true"'],
        ["##var", "id", "name", "cooldown", "max_level"],
        ["##type", "int", "string", "float", "int"],
        [None, 1001, "火球术", 1.5, 5],
        [None, 1002, "冰箭", 0.8, max_level_of_ice_arrow],
        [None, 1003, "雷击", 5, 10],
    ]
    save(data_tables / "skills.xlsx", [("Sheet1", rows, [])])


def mail(data_tables):
    # filling-data.md: the __beans__ sheet, a struct over two columns, and a
    # list with one element per row.
    beans = [
        ["##export"],
        ["##var", "full_name", "parent", "valueType", "alias", "sep", "comment", "tags", "group", "*fields"],
        ["##var", None, None, None, None, None, None, None, None, "name", "alias", "type", "group", "comment", "tags", "variants"],
        [None, "Reward", None, None, None, ",", "一份奖励", None, None, "item_id", None, "int", None, "道具编号"],
        [None, None, None, None, None, None, None, None, None, "count", None, "int", None, "数量"],
        [None, "Pos", None, None, None, None, None, None, None, "x", None, "int"],
        [None, None, None, None, None, None, None, None, None, "y", None, "int"],
    ]
    spawn = [
        ["##export", 'full_name="mail.TbSpawn" & read_schema_from_file="true"'],
        ["##var", "id", "pos", None],
        ["##type", "int", "Pos", None],
        ["##+", None, "x", "y"],
        [None, 1, 10, 20],
        [None, 2, 15, 5],
    ]
    drop = [
        ["##export", 'full_name="mail.TbDrop" & read_schema_from_file="true"'],
        ["##var", "id", "*drops", None],
        ["##type", "int", "list,Reward", None],
        ["##+", None, "item_id", "count"],
        [None, 1, 1001, 5],
        [None, None, 1002, 1],
        [None, 2, 2001, 9],
    ]
    save(data_tables / "mail.xlsx", [
        ("Spawn", spawn, ["C2:D2"]),
        ("Drop", drop, ["C2:D2"]),
        ("__beans__", beans, ["J2:P2"]),
    ])


def goods(data_tables):
    # organizing-tables.md: a comment row, a disabled column, a notes column
    # and a disabled row.
    rows = [
        ["##export", 'full_name="shop.TbGoods" & read_schema_from_file="true"'],
        ["##var", "id", "item_id", "price", "#discount", None],
        ["##type", "int", "int#ref=demo.TbItem", "int", "int", None],
        ["##", "商品编号", "卖的道具", "价格（金币）", "折后价，暂不使用", "备注"],
        [None, 1, 1001, 100, 90, "首发"],
        ["##", 2, 1002, 50, 45, "已下架"],
        [None, 3, 1003, 30, None, None],
    ]
    save(data_tables / "goods.xlsx", [("Sheet1", rows, [])])


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    data_tables = Path(sys.argv[1]) / "DataTables"
    bad_int = "--bad-int" in sys.argv[2:]
    skills(data_tables, bad_int)
    if not bad_int:
        mail(data_tables)
        goods(data_tables)


if __name__ == "__main__":
    main()
