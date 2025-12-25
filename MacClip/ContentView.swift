//
//  ContentView.swift
//  MacClip
//
//  Created by kiennd on 25/12/25.
//


import SwiftUI

struct ContentView: View {
    @ObservedObject var clipboardManager = ClipboardManager.shared
    @State private var searchText = ""
    @State private var hoveredItem: UUID?
    
    var filteredItems: [ClipboardItem] {
        if searchText.isEmpty {
            return clipboardManager.items
        } else {
            return clipboardManager.items.filter { 
                $0.content.localizedCaseInsensitiveContains(searchText) 
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "doc.on.clipboard.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                    
                    Text("Clipboard Manager")
                        .font(.headline)
                    
                    Spacer()
                    
                    Button(action: {
                        clipboardManager.clearAll()
                    }) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.plain)
                    .help("Xóa tất cả")
                }
                .padding(.horizontal)
                .padding(.top, 12)
                
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Tìm kiếm...", text: $searchText)
                        .textFieldStyle(.plain)
                    
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(8)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
                
                Divider()
            }
            
            // List
            if filteredItems.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    
                    Text(searchText.isEmpty ? "Chưa có lịch sử" : "Không tìm thấy")
                        .foregroundColor(.gray)
                        .font(.callout)
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(filteredItems) { item in
                            ClipboardItemRow(
                                item: item,
                                isHovered: hoveredItem == item.id
                            )
                            .onTapGesture {
                                clipboardManager.copyToClipboard(item)
                                // Đóng popover sau khi copy
                                NSApp.keyWindow?.close()
                            }
                            .onHover { hovering in
                                hoveredItem = hovering ? item.id : nil
                            }
                            .contextMenu {
                                Button("Copy") {
                                    clipboardManager.copyToClipboard(item)
                                }
                                
                                Button("Xóa", role: .destructive) {
                                    clipboardManager.deleteItem(item)
                                }
                            }
                            
                            if item.id != filteredItems.last?.id {
                                Divider()
                                    .padding(.leading, 12)
                            }
                        }
                    }
                }
            }
            
            // Footer
            Divider()
            
            HStack {
                Text("\(filteredItems.count) mục")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Spacer()
                
                Text("⌘⇧V để mở")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .frame(width: 400, height: 500)
    }
}

struct ClipboardItemRow: View {
    let item: ClipboardItem
    let isHovered: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            Image(systemName: "doc.text")
                .foregroundColor(.blue)
                .font(.system(size: 16))
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                // Content preview
                Text(item.content)
                    .lineLimit(3)
                    .font(.system(size: 13))
                    .foregroundColor(.primary)
                
                // Timestamp
                Text(timeAgoString(from: item.timestamp))
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Copy indicator
            if isHovered {
                Image(systemName: "doc.on.doc")
                    .foregroundColor(.blue)
                    .font(.system(size: 14))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(isHovered ? Color.blue.opacity(0.1) : Color.clear)
        .contentShape(Rectangle())
    }
    
    func timeAgoString(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = Locale(identifier: "vi_VN")
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

#Preview {
    ContentView()
}