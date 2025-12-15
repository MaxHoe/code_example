
import PromiseKit
import RealmSwift
import MediaPlayer

// MARK: Events

extension WhatToDoDetailViewModel {
    public enum EventType: String, CaseIterable {
        case onFinish, onComments, onObjectsPage
    }
    
    struct CellTypeInstruction {
        var id: Int
        var name: String
        var text: String
        var list: [String]
    }
    
    struct CellTypeGroupHeader {
        var type: CollectionViewTypes
        var backColor: UIColor
        var textColor: UIColor? = UIColor(hex: Colors.green, alpha: 1)
    }
    
    
    struct CellTypeSubTitle {
        var text: String
    }
    struct CellTypeObject {
        var text: String
        var time: String
        var distance: String
        var color: String
        var isLast: Bool
    }
    
    struct CellTypeAudio: Equatable {
        var id: Int
        var audioUrl: String
        var title: String
        var imageUrl: String
        var commentsCount: Int
        var rating: Double
        var city: String
        var sound: Bool
    }
    
    struct CellTypeSpace {
        var height: CGFloat
    }
}

// MARK: Initialize

extension WhatToDoDetailViewModel {
    func initialize<T: ModelProtocol>(_ receivedModel: T, completion: @escaping () -> Void) {
        guard let unwarp = receivedModel as? WhatToDoDetailModel else { unwarpError(); return }; model = unwarp
        
        completion()
    }
}

// MARK: View Model

final class WhatToDoDetailViewModel: BaseViewModel, ViewModelProtocol {
    
    public var model = WhatToDoDetailModel()
    
    // MARK: Factory
    
    public var realmData = [Any]()
    public func loadRealmData() {
        realmData.removeAll()
        realmData.append("HeaderPhoto")
        realmData.append("ShortInfo")
        if !model.selectedTour.previewText.isEmpty {
            realmData.append(CellTypeSpace(height: 8))
            realmData.append("DetailText")
        }
        realmData.append(CellTypeSpace(height: 8))
        realmData.append(CellTypeGroupHeader(type: .whatDoingPhoto, backColor: .white))
        realmData.append(CellTypeSpace(height: 28))
        realmData.append("Gallery")
        realmData.append("Simillar")

        
    }
    
    // MARK: Private
    
    // MARK: Public
    
    public func loadObject(id: Int, completion: @escaping () -> Void) {
        AlertManager.shared.loading(isShow: true)
        api.loadObject(id: id) { [weak self] object in
            guard let self = self else {
                AlertManager.shared.loading(isShow: false)
                return
            }
            AlertManager.shared.loading(isShow: false)
            self.model.selectedObject = object
            completion()
        }
    }
    
    public func loadWhatToDo(id: Int, completion: @escaping () -> Void) {
        AlertManager.shared.loading(isShow: true)
        api.loadWhatToDo(id: id) { [weak self] tour in
                self?.model.selectedTour = tour
            AlertManager.shared.loading(isShow: false)
                completion()
        }
    }
    
}

// MARK: Model

class WhatToDoDetailModel: ModelProtocol {
    static let eventBus = "EventBus.Module.WhatToDoDetail"
    
    var isCollapsed: Bool = true
    
    var selectedObject: Model.ObjectDetail!

    var selectedRoute: Model.RouteDetail!
    var selectedTour = Model.WhatToDoDetail()
    var comments: [Model.Comment] = []
    
    var isFavorite = Bool()
    
    var isSeeking = Bool()
    
    var mediaItems = [WhatToDoDetailViewModel.CellTypeAudio]()
}
