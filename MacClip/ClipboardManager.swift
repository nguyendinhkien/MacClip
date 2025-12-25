//
//  ClipboardManager.swift
//  MacClip
//
//  Created by kiennd on 25/12/25.
//

import Foundation
import AppKit
import Combine

class ClipboardManager: ObservableObject {
    static let shared = ClipboardManager()
    
    @Published var items: [ClipboardItem] = []
    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private let pasteboard = NSPasteboard.general
    private let maxItems = 100
    
    private init() {
        loadItems()
        startMonitoring()
    }
    
    func startMonitoring() {
        lastChangeCount = pasteboard.changeCount
        
        // Kiểm tra clipboard mỗi 0.5 giây
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkClipboard()
        }
    }
    
    private func checkClipboard() {
        guard pasteboard.changeCount != lastChangeCount else { return }
        
        lastChangeCount = pasteboard.changeCount
        
        if let string = pasteboard.string(forType: .string), !string.isEmpty {
            // Không thêm nếu item giống với item cuối cùng
            if let lastItem = items.first, lastItem.content == string {
                return
            }
            
            addItem(content: string)
        }
    }
    
    func addItem(content: String) {
        let newItem = ClipboardItem(content: content)
        items.insert(newItem, at: 0)
        
        // Giới hạn số lượng items
        if items.count > maxItems {
            items = Array(items.prefix(maxItems))
        }
        
        saveItems()
    }
    
    func copyToClipboard(_ item: ClipboardItem) {
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
        lastChangeCount = pasteboard.changeCount
    }
    
    func deleteItem(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        saveItems()
    }
    
    func clearAll() {
        items.removeAll()
        saveItems()
    }
    
    // MARK: - Persistence
    
    private func saveItems() {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(items) {
            UserDefaults.standard.set(encoded, forKey: "clipboardItems")
        }
    }
    
    private func loadItems() {
        if let data = UserDefaults.standard.data(forKey: "clipboardItems") {
            let decoder = JSONDecoder()
            if let decoded = try? decoder.decode([ClipboardItem].self, from: data) {
                items = decoded
            }
        }
    }
}
