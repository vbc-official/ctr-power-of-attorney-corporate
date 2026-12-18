import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
