<#
.SYNOPSIS
PowerShell runner for standalone skill repository ctr-power-of-attorney-corporate.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/ctr-power-of-attorney-corporate'
)

$ErrorActionPreference = 'Stop'
$SkillId = '120'
$SkillSlug = 'ctr-power-of-attorney-corporate'
$RepoUrl = 'https://github.com/vbc-official/ctr-power-of-attorney-corporate.git'

$RequiredInputs = @(
    @{ Field = 'Bên Ủy quyền (Pháp nhân & Người ĐDPL)'; Detail = 'Tên công ty, MST, địa chỉ, họ tên và chức danh Người đại diện theo pháp luật.' },
    @{ Field = 'Bên Nhận ủy quyền'; Detail = 'Họ tên, số CCCD/Hộ chiếu, ngày cấp, nơi cấp, chức vụ tại công ty (hoặc luật sư/đơn vị dịch vụ).' },
    @{ Field = 'Phạm vi & Hạn mức ủy quyền'; Detail = 'Được ký loại hợp đồng nào, giá trị tối đa mỗi hợp đồng (ví dụ <= 500 triệu VNĐ), hay chỉ làm việc với cơ quan X.' },
    @{ Field = 'Quyền ủy quyền lại'; Detail = 'Có được phép ủy quyền lại cho người thứ ba hay không (mặc định là Không).' },
    @{ Field = 'Thời hạn ủy quyền'; Detail = 'Từ ngày đến ngày cụ thể, hoặc cho đến khi hoàn thành công việc được ủy quyền.' }
)
$Checklist = @(
    'Giấy ủy quyền pháp nhân chuẩn thể thức hành chính và Bộ luật Dân sự 2015.',
    'Phạm vi công việc, hạn mức giá trị và các hành vi bị loại trừ rõ ràng.',
    'Điều khoản cấm ủy quyền lại, thời hạn hiệu lực và chấm dứt tự động khi nghỉ việc.',
    'Chữ ký xác nhận của cả Bên Ủy quyền và Bên Nhận ủy quyền.'
)

$WorkflowSteps = @(
    @{ Step = 'Kiểm tra Điều lệ công ty về quyền ủy quyền của Người ĐDPL'; Actions = @('Xác minh xem Điều lệ công ty có hạn chế việc Người đại diện theo pháp luật ủy quyền cho người khác ký hợp đồng giá trị lớn hay không.', 'Nếu công ty có nhiều Người đại diện theo pháp luật, kiểm tra đúng người có thẩm quyền trong lĩnh vực ủy quyền.') },
    @{ Step = 'Xác định chính xác Phạm vi và Giới hạn giá trị (Authority Cap)'; Actions = @('Liệt kê cụ thể các hành vi được phép: Đàm phán, ký kết hợp đồng, phụ lục, biên bản nghiệm thu, xuất hóa đơn hoặc nộp/nhận hồ sơ tại cơ quan nhà nước.', 'Nếu ủy quyền ký hợp đồng thương mại, bắt buộc ghi rõ hạn mức tối đa trên một giao dịch (hoặc tổng hạn mức) và loại trừ các hợp đồng vay vốn, thế chấp tài sản (trừ khi có Nghị quyết HĐQT/HĐTV).') },
    @{ Step = 'Quy định Nghĩa vụ báo cáo, Bảo mật và Cấm ủy quyền lại'; Actions = @('Ghi rõ Bên nhận ủy quyền không được tự ý ủy quyền lại cho bên thứ ba nếu chưa có sự đồng ý bằng văn bản của Bên ủy quyền.', 'Quy định trách nhiệm cá nhân nếu Bên nhận ủy quyền ký vượt quá phạm vi hoặc gây thiệt hại cho công ty.') },
    @{ Step = 'Thiết lập Thời hạn và Điều kiện chấm dứt ủy quyền'; Actions = @('Ghi rõ ngày có hiệu lực và ngày hết hạn (hoặc theo vụ việc cụ thể).', 'Bổ sung điều khoản Giấy ủy quyền tự động chấm dứt hiệu lực ngay khi Bên nhận ủy quyền nghỉ việc, bị miễn nhiệm hoặc có thông báo thu hồi ủy quyền bằng văn bản.') },
    @{ Step = 'Trình bày thể thức ký và Lưu ý công chứng (nếu cần)'; Actions = @('Bố trí chữ ký của cả Bên Ủy quyền (ký, ghi rõ họ tên, đóng dấu công ty) và Bên Nhận ủy quyền (ký xác nhận đồng ý nhận ủy quyền).', 'Lưu ý: Ủy quyền tham gia tố tụng tại Tòa án hoặc giao dịch bất động sản có thể yêu cầu công chứng/chứng thực chữ ký hoặc kèm Quyết định bổ nhiệm nếu cơ quan nhà nước yêu cầu.') }
)
$Rules = @(
    'Hậu quả vượt quá phạm vi (Điều 143 BLDS 2015): Giao dịch do người đại diện xác lập vượt quá phạm vi ủy quyền không làm phát sinh quyền, nghĩa vụ của doanh nghiệp đối với phần vượt quá, trừ trường hợp doanh nghiệp đồng ý hoặc biết mà không phản đối.',
    'Cách ghi chức danh khi người được ủy quyền ký hợp đồng thay Giám đốc: Ghi ''TUQ. GIÁM ĐỐC'' (Thừa ủy quyền) hoặc ''KT. GIÁM ĐỐC / PHÓ GIÁM ĐỐC'' (nếu là cấp phó theo phân công).',
    'Ủy quyền thường xuyên vs Ủy quyền theo vụ việc: Ủy quyền theo vụ việc (nộp hồ sơ thuế/Sở KH&ĐT) nên ghi đích danh tên cơ quan và mã hồ sơ/nội dung công việc.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Soạn thảo Giấy ủy quyền pháp nhân ký hợp đồng và làm việc cơ quan nhà nước'
            Category = 'Hợp đồng B2B & Hành chính Nghị định 30/2020'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
