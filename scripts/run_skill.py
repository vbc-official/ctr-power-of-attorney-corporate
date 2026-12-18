#!/usr/bin/env python3
"""Python runner and input validator for ctr-power-of-attorney-corporate."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "120",
  "slug": "ctr-power-of-attorney-corporate",
  "title": "Soạn thảo Giấy ủy quyền pháp nhân ký hợp đồng và làm việc cơ quan nhà nước",
  "description": "Soạn thảo Giấy ủy quyền của doanh nghiệp cho Phó Giám đốc, Trưởng phòng hoặc nhân sự thay mặt Người đại diện theo pháp luật ký kết hợp đồng, nghiệm thu thanh toán hoặc làm việc với cơ quan Thuế, Sở KH&ĐT, Hải quan, Ngân hàng.",
  "category": "Hợp đồng B2B & Hành chính Nghị định 30/2020",
  "language": "vi",
  "nd30Compliant": true,
  "inputsRequired": [
    {
      "field": "Bên Ủy quyền (Pháp nhân & Người ĐDPL)",
      "detail": "Tên công ty, MST, địa chỉ, họ tên và chức danh Người đại diện theo pháp luật."
    },
    {
      "field": "Bên Nhận ủy quyền",
      "detail": "Họ tên, số CCCD/Hộ chiếu, ngày cấp, nơi cấp, chức vụ tại công ty (hoặc luật sư/đơn vị dịch vụ)."
    },
    {
      "field": "Phạm vi & Hạn mức ủy quyền",
      "detail": "Được ký loại hợp đồng nào, giá trị tối đa mỗi hợp đồng (ví dụ <= 500 triệu VNĐ), hay chỉ làm việc với cơ quan X."
    },
    {
      "field": "Quyền ủy quyền lại",
      "detail": "Có được phép ủy quyền lại cho người thứ ba hay không (mặc định là Không)."
    },
    {
      "field": "Thời hạn ủy quyền",
      "detail": "Từ ngày đến ngày cụ thể, hoặc cho đến khi hoàn thành công việc được ủy quyền."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm tra Điều lệ công ty về quyền ủy quyền của Người ĐDPL",
      "actions": [
        "Xác minh xem Điều lệ công ty có hạn chế việc Người đại diện theo pháp luật ủy quyền cho người khác ký hợp đồng giá trị lớn hay không.",
        "Nếu công ty có nhiều Người đại diện theo pháp luật, kiểm tra đúng người có thẩm quyền trong lĩnh vực ủy quyền."
      ]
    },
    {
      "stepTitle": "Xác định chính xác Phạm vi và Giới hạn giá trị (Authority Cap)",
      "actions": [
        "Liệt kê cụ thể các hành vi được phép: Đàm phán, ký kết hợp đồng, phụ lục, biên bản nghiệm thu, xuất hóa đơn hoặc nộp/nhận hồ sơ tại cơ quan nhà nước.",
        "Nếu ủy quyền ký hợp đồng thương mại, bắt buộc ghi rõ hạn mức tối đa trên một giao dịch (hoặc tổng hạn mức) và loại trừ các hợp đồng vay vốn, thế chấp tài sản (trừ khi có Nghị quyết HĐQT/HĐTV)."
      ]
    },
    {
      "stepTitle": "Quy định Nghĩa vụ báo cáo, Bảo mật và Cấm ủy quyền lại",
      "actions": [
        "Ghi rõ Bên nhận ủy quyền không được tự ý ủy quyền lại cho bên thứ ba nếu chưa có sự đồng ý bằng văn bản của Bên ủy quyền.",
        "Quy định trách nhiệm cá nhân nếu Bên nhận ủy quyền ký vượt quá phạm vi hoặc gây thiệt hại cho công ty."
      ]
    },
    {
      "stepTitle": "Thiết lập Thời hạn và Điều kiện chấm dứt ủy quyền",
      "actions": [
        "Ghi rõ ngày có hiệu lực và ngày hết hạn (hoặc theo vụ việc cụ thể).",
        "Bổ sung điều khoản Giấy ủy quyền tự động chấm dứt hiệu lực ngay khi Bên nhận ủy quyền nghỉ việc, bị miễn nhiệm hoặc có thông báo thu hồi ủy quyền bằng văn bản."
      ]
    },
    {
      "stepTitle": "Trình bày thể thức ký và Lưu ý công chứng (nếu cần)",
      "actions": [
        "Bố trí chữ ký của cả Bên Ủy quyền (ký, ghi rõ họ tên, đóng dấu công ty) và Bên Nhận ủy quyền (ký xác nhận đồng ý nhận ủy quyền).",
        "Lưu ý: Ủy quyền tham gia tố tụng tại Tòa án hoặc giao dịch bất động sản có thể yêu cầu công chứng/chứng thực chữ ký hoặc kèm Quyết định bổ nhiệm nếu cơ quan nhà nước yêu cầu."
      ]
    }
  ],
  "rules": [
    "Hậu quả vượt quá phạm vi (Điều 143 BLDS 2015): Giao dịch do người đại diện xác lập vượt quá phạm vi ủy quyền không làm phát sinh quyền, nghĩa vụ của doanh nghiệp đối với phần vượt quá, trừ trường hợp doanh nghiệp đồng ý hoặc biết mà không phản đối.",
    "Cách ghi chức danh khi người được ủy quyền ký hợp đồng thay Giám đốc: Ghi 'TUQ. GIÁM ĐỐC' (Thừa ủy quyền) hoặc 'KT. GIÁM ĐỐC / PHÓ GIÁM ĐỐC' (nếu là cấp phó theo phân công).",
    "Ủy quyền thường xuyên vs Ủy quyền theo vụ việc: Ủy quyền theo vụ việc (nộp hồ sơ thuế/Sở KH&ĐT) nên ghi đích danh tên cơ quan và mã hồ sơ/nội dung công việc."
  ],
  "pitfalls": [
    "Viết phạm vi ủy quyền quá chung chung ('được toàn quyền thay mặt Giám đốc ký mọi hợp đồng'), tạo lỗ hổng rủi ro tài chính cực lớn cho doanh nghiệp.",
    "Quên ghi điều khoản chấm dứt hiệu lực khi nhân sự nghỉ việc hoặc không thông báo thu hồi ủy quyền cho đối tác quen biết, khiến công ty vẫn phải chịu trách nhiệm theo Điều 143 BLDS.",
    "Thiếu số CCCD/Hộ chiếu của người nhận ủy quyền khiến cơ quan Thuế/Ngân hàng/Sở KH&ĐT từ chối tiếp nhận hồ sơ."
  ],
  "checklist": [
    "Giấy ủy quyền pháp nhân chuẩn thể thức hành chính và Bộ luật Dân sự 2015.",
    "Phạm vi công việc, hạn mức giá trị và các hành vi bị loại trừ rõ ràng.",
    "Điều khoản cấm ủy quyền lại, thời hạn hiệu lực và chấm dứt tự động khi nghỉ việc.",
    "Chữ ký xác nhận của cả Bên Ủy quyền và Bên Nhận ủy quyền."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
