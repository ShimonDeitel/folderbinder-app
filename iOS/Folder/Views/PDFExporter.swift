import UIKit

/// Renders a full multi-page history dossier for one member using
/// UIGraphicsPDFRenderer. Pure UIKit drawing, no networking.
enum PDFExporter {

    private static let pageSize = CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter
    private static let margin: CGFloat = 48

    static func export(member: FamilyMember) -> URL? {
        let fileName = member.name
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .joined()
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Folder-\(fileName.isEmpty ? "Member" : fileName)-History.pdf")

        let renderer = UIGraphicsPDFRenderer(bounds: pageSize)
        do {
            try renderer.writePDF(to: url) { ctx in
                var cursor = startPage(ctx)

                cursor = drawTitle(member: member, at: cursor, ctx: ctx)
                cursor = drawProfile(member: member, at: cursor, ctx: ctx)

                let vaccinations = (member.vaccinations ?? []).sorted { $0.dateGiven > $1.dateGiven }
                if !vaccinations.isEmpty {
                    cursor = drawHeading("Vaccinations", at: cursor, ctx: ctx)
                    for vac in vaccinations {
                        var line = "\(vac.name)  |  given \(dateString(vac.dateGiven))"
                        if let due = vac.nextDueDate { line += "  |  next due \(dateString(due))" }
                        cursor = drawBody(line, at: cursor, ctx: ctx)
                        if !vac.notes.isEmpty {
                            cursor = drawNote(vac.notes, at: cursor, ctx: ctx)
                        }
                    }
                }

                let medications = (member.medications ?? []).sorted { $0.name < $1.name }
                if !medications.isEmpty {
                    cursor = drawHeading("Medications", at: cursor, ctx: ctx)
                    for med in medications {
                        var line = med.name
                        if !med.dose.isEmpty { line += "  |  \(med.dose)" }
                        if !med.schedule.isEmpty { line += "  |  \(med.schedule)" }
                        line += med.isActive ? "  |  active" : "  |  stopped"
                        cursor = drawBody(line, at: cursor, ctx: ctx)
                        if !med.notes.isEmpty {
                            cursor = drawNote(med.notes, at: cursor, ctx: ctx)
                        }
                    }
                }

                let visits = (member.visits ?? []).sorted { $0.date > $1.date }
                if !visits.isEmpty {
                    cursor = drawHeading("Doctor visits", at: cursor, ctx: ctx)
                    for visit in visits {
                        var line = "\(dateString(visit.date))  |  \(visit.provider)"
                        if !visit.reason.isEmpty { line += "  |  \(visit.reason)" }
                        cursor = drawBody(line, at: cursor, ctx: ctx)
                        if !visit.notes.isEmpty {
                            cursor = drawNote(visit.notes, at: cursor, ctx: ctx)
                        }
                    }
                }

                let documents = (member.documents ?? []).sorted { $0.addedAt > $1.addedAt }
                if !documents.isEmpty {
                    cursor = drawHeading("Attached documents", at: cursor, ctx: ctx)
                    for doc in documents {
                        cursor = drawBody("\(doc.title)  |  added \(dateString(doc.addedAt))",
                                          at: cursor, ctx: ctx)
                        cursor = drawImage(doc.imageData, at: cursor, ctx: ctx)
                    }
                }

                drawFooter(ctx: ctx)
                _ = cursor
            }
            return url
        } catch {
            return nil
        }
    }

    // MARK: Drawing primitives

    private static func startPage(_ ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        ctx.beginPage()
        return margin
    }

    private static func ensureRoom(_ needed: CGFloat, at y: CGFloat,
                                   ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        if y + needed > pageSize.height - margin {
            drawFooter(ctx: ctx)
            ctx.beginPage()
            return margin
        }
        return y
    }

    private static func draw(_ text: String, font: UIFont, color: UIColor,
                             at y: CGFloat, spacingAfter: CGFloat,
                             ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        let width = pageSize.width - margin * 2
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
        let bounds = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attrs, context: nil)
        var cursor = ensureRoom(bounds.height + spacingAfter, at: y, ctx: ctx)
        (text as NSString).draw(
            with: CGRect(x: margin, y: cursor, width: width, height: bounds.height),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attrs, context: nil)
        cursor += bounds.height + spacingAfter
        return cursor
    }

    private static let inkColor = UIColor(red: 0.13, green: 0.18, blue: 0.165, alpha: 1)
    private static let mintColor = UIColor(red: 0.24, green: 0.55, blue: 0.45, alpha: 1)
    private static let softColor = UIColor(red: 0.13, green: 0.18, blue: 0.165, alpha: 0.6)

    private static func drawTitle(member: FamilyMember, at y: CGFloat,
                                  ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        var cursor = draw("Folder  |  Family Medical Binder",
                          font: .systemFont(ofSize: 10, weight: .semibold),
                          color: mintColor, at: y, spacingAfter: 6, ctx: ctx)
        cursor = draw("\(member.name): full medical history",
                      font: .systemFont(ofSize: 26, weight: .bold),
                      color: inkColor, at: cursor, spacingAfter: 4, ctx: ctx)
        cursor = draw("Exported \(dateString(Date())). Kept 100 percent on device by the Folder app.",
                      font: .systemFont(ofSize: 10, weight: .regular),
                      color: softColor, at: cursor, spacingAfter: 18, ctx: ctx)
        return cursor
    }

    private static func drawProfile(member: FamilyMember, at y: CGFloat,
                                    ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        var cursor = drawHeading("Profile", at: y, ctx: ctx)
        cursor = drawBody("Born \(dateString(member.birthdate))  |  \(member.ageDescription)  |  Blood type \(member.bloodType)",
                          at: cursor, ctx: ctx)
        let allergies = member.allergies.isEmpty ? "No known allergies" : member.allergies.joined(separator: ", ")
        cursor = drawBody("Allergies: \(allergies)", at: cursor, ctx: ctx)
        if !member.conditions.isEmpty {
            cursor = drawBody("Conditions: \(member.conditions.joined(separator: ", "))", at: cursor, ctx: ctx)
        }
        if !member.emergencyContactName.isEmpty || !member.emergencyContactPhone.isEmpty {
            cursor = drawBody("Emergency contact: \(member.emergencyContactName) \(member.emergencyContactPhone)",
                              at: cursor, ctx: ctx)
        }
        return cursor
    }

    private static func drawHeading(_ text: String, at y: CGFloat,
                                    ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        let cursor = ensureRoom(50, at: y, ctx: ctx)
        return draw(text.uppercased(),
                    font: .systemFont(ofSize: 12, weight: .heavy),
                    color: mintColor, at: cursor + 12, spacingAfter: 8, ctx: ctx)
    }

    private static func drawBody(_ text: String, at y: CGFloat,
                                 ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        draw(text, font: .systemFont(ofSize: 12, weight: .medium),
             color: inkColor, at: y, spacingAfter: 6, ctx: ctx)
    }

    private static func drawNote(_ text: String, at y: CGFloat,
                                 ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        draw("   \(text)", font: .systemFont(ofSize: 10, weight: .regular),
             color: softColor, at: y, spacingAfter: 8, ctx: ctx)
    }

    private static func drawImage(_ data: Data, at y: CGFloat,
                                  ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        guard let image = UIImage(data: data), image.size.width > 0 else { return y }
        let maxWidth = (pageSize.width - margin * 2) * 0.6
        let maxHeight: CGFloat = 260
        let scale = min(maxWidth / image.size.width, maxHeight / image.size.height, 1)
        let drawSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let cursor = ensureRoom(drawSize.height + 12, at: y, ctx: ctx)
        image.draw(in: CGRect(origin: CGPoint(x: margin, y: cursor), size: drawSize))
        return cursor + drawSize.height + 12
    }

    private static func drawFooter(ctx: UIGraphicsPDFRendererContext) {
        let text = "Generated by Folder. All data lives only on the owner's device."
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 8, weight: .regular),
            .foregroundColor: softColor
        ]
        (text as NSString).draw(
            at: CGPoint(x: margin, y: pageSize.height - margin + 16),
            withAttributes: attrs)
    }

    private static func dateString(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        return fmt.string(from: date)
    }
}
