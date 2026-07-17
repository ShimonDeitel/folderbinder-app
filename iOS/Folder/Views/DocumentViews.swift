import SwiftUI
import SwiftData
import PhotosUI

// MARK: - List

struct DocumentListView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var scheme
    @Bindable var member: FamilyMember
    @State private var showAdd = false

    private var sorted: [MedicalDocument] {
        (member.documents ?? []).sorted { $0.addedAt > $1.addedAt }
    }

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ZStack {
            AmbientBackground()

            if sorted.isEmpty {
                RecordEmptyState(icon: "doc.fill",
                                 title: "No documents yet",
                                 message: "Snap or pick photos of lab results, prescriptions and reports. They stay on this device.")
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(Array(sorted.enumerated()), id: \.element.persistentModelID) { index, doc in
                            DocumentTile(document: doc) { context.delete(doc) }
                                .cascadeIn(index: index)
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationTitle("Documents")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .bold))
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            DocumentFormView(member: member)
        }
    }
}

struct DocumentTile: View {
    @Environment(\.colorScheme) private var scheme
    let document: MedicalDocument
    let onDelete: () -> Void
    @State private var showViewer = false

    var body: some View {
        Button {
            showViewer = true
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                if let image = UIImage(data: document.imageData) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 130)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                } else {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Theme.mint.opacity(0.12))
                        .frame(height: 130)
                        .overlay(
                            Image(systemName: "doc.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(Theme.mint)
                        )
                }
                Text(document.title)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.ink(scheme))
                    .lineLimit(1)
                Text(document.addedAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(Theme.inkSoft(scheme))
            }
            .padding(10)
            .glassPanel(radius: Theme.cornerRadiusSmall)
        }
        .buttonStyle(FlipPressStyle())
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
        .sheet(isPresented: $showViewer) {
            DocumentViewer(document: document)
        }
    }
}

struct DocumentViewer: View {
    @Environment(\.dismiss) private var dismiss
    let document: MedicalDocument

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                if let image = UIImage(data: document.imageData) {
                    ScrollView([.horizontal, .vertical]) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .containerRelativeFrame([.horizontal, .vertical])
                    }
                }
            }
            .navigationTitle(document.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Form

struct DocumentFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    let member: FamilyMember

    @State private var title = ""
    @State private var pickedItem: PhotosPickerItem?
    @State private var imageData: Data?

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        PhotosPicker(selection: $pickedItem, matching: .images) {
                            if let imageData, let image = UIImage(data: imageData) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 240)
                                    .frame(maxWidth: .infinity)
                                    .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadiusSmall, style: .continuous))
                            } else {
                                VStack(spacing: 10) {
                                    Image(systemName: "photo.badge.plus")
                                        .font(.system(size: 34, weight: .medium))
                                        .foregroundStyle(Theme.mint)
                                    Text("Pick a photo of the record")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(Theme.inkSoft(scheme))
                                }
                                .frame(height: 240)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: Theme.cornerRadiusSmall, style: .continuous)
                                        .fill(Theme.mint.opacity(0.10))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: Theme.cornerRadiusSmall, style: .continuous)
                                                .strokeBorder(Theme.mint.opacity(0.35),
                                                              style: StrokeStyle(lineWidth: 1.5, dash: [7]))
                                        )
                                )
                            }
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            Text("Title")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Theme.inkSoft(scheme))
                            TextField("e.g. Blood test, March", text: $title)
                        }
                        .padding(18)
                        .glassPanel(radius: Theme.cornerRadiusSmall)
                    }
                    .padding(20)
                }
                .scrollDismissesKeyboard(.immediately)
                .dismissKeyboardOnTap()
            }
            .navigationTitle("New document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        guard let imageData else { return }
                        let doc = MedicalDocument(
                            title: title.trimmingCharacters(in: .whitespaces).isEmpty
                                ? "Untitled record"
                                : title.trimmingCharacters(in: .whitespaces),
                            imageData: imageData
                        )
                        if member.documents == nil { member.documents = [] }
                        member.documents?.append(doc)
                        dismiss()
                    }
                    .font(.headline)
                    .disabled(imageData == nil)
                }
            }
            .onChange(of: pickedItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let downsized = ImageDownsizer.downsize(data: data, maxDimension: 2000) {
                        imageData = downsized
                    }
                }
            }
        }
        .tint(Theme.mint)
    }
}

// MARK: - Downsizer

enum ImageDownsizer {
    /// Re-encode as JPEG capped at maxDimension so the store stays lean.
    static func downsize(data: Data, maxDimension: CGFloat) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let largest = max(image.size.width, image.size.height)
        guard largest > maxDimension else {
            return image.jpegData(compressionQuality: 0.85) ?? data
        }
        let scale = maxDimension / largest
        let newSize = CGSize(width: image.size.width * scale,
                             height: image.size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: 0.85)
    }
}
