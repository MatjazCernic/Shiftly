import Foundation
import StoreKit
import Combine

class StoreManager: ObservableObject {
    @Published var products: [Product] = []
    @Published var purchased: Bool = false

    #if DEBUG
    init() {
        self.purchased = true // simulator / debug vedno ima premium
    }
    #endif

    func fetchProducts() {
        Task {
            do {
                let storeProducts = try await Product.products(for: ["com.shiftly.premium"])
                await MainActor.run { self.products = storeProducts }
            } catch {
                print("Failed to fetch products: \(error)")
            }
        }
    }

    func purchase(_ product: Product) {
        Task {
            do {
                let result = try await product.purchase()
                if case .success = result {
                    await MainActor.run { self.purchased = true }
                }
            } catch {
                print("Purchase failed: \(error)")
            }
        }
    }
    func restore() {
            Task {
                do {
                    try await AppStore.sync()
                    // po potrebi osveži status
                    await MainActor.run {
                        self.purchased = true
                    }
                } catch {
                    print("Restore failed: \(error)")
                }
            }
        }
}
