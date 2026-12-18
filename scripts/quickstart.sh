#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="120"
SKILL_SLUG="ctr-power-of-attorney-corporate"
REPO_URL="https://github.com/vbc-official/ctr-power-of-attorney-corporate.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Bên Ủy quyền (Pháp nhân & Người ĐDPL)" "Tên công ty, MST, địa chỉ, họ tên và chức danh Người đại diện theo pháp luật."
  printf '  - %s: %s\n' "Bên Nhận ủy quyền" "Họ tên, số CCCD/Hộ chiếu, ngày cấp, nơi cấp, chức vụ tại công ty (hoặc luật sư/đơn vị dịch vụ)."
  printf '  - %s: %s\n' "Phạm vi & Hạn mức ủy quyền" "Được ký loại hợp đồng nào, giá trị tối đa mỗi hợp đồng (ví dụ <= 500 triệu VNĐ), hay chỉ làm việc với cơ quan X."
  printf '  - %s: %s\n' "Quyền ủy quyền lại" "Có được phép ủy quyền lại cho người thứ ba hay không (mặc định là Không)."
  printf '  - %s: %s\n' "Thời hạn ủy quyền" "Từ ngày đến ngày cụ thể, hoặc cho đến khi hoàn thành công việc được ủy quyền."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Giấy ủy quyền pháp nhân chuẩn thể thức hành chính và Bộ luật Dân sự 2015."
  printf '%s\n' "2. [ ] Phạm vi công việc, hạn mức giá trị và các hành vi bị loại trừ rõ ràng."
  printf '%s\n' "3. [ ] Điều khoản cấm ủy quyền lại, thời hạn hiệu lực và chấm dứt tự động khi nghỉ việc."
  printf '%s\n' "4. [ ] Chữ ký xác nhận của cả Bên Ủy quyền và Bên Nhận ủy quyền."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
