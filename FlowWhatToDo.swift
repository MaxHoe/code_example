

import PromiseKit
import Foundation
import SwiftEventBus

// MARK: Coordinator
extension FlowCoordinator {
    public func runFlowWhatToDo() {
        var flow: FlowWhatToDo? = FlowWhatToDo()
        flow?.onFinishFlow = { flow = nil }
        flow?.start()
    }
}

// MARK: Flow Models
final class FlowWhatToDoModels {
    fileprivate var modelList = WhatToDoModel()          
    fileprivate var modelDetail = WhatToDoDetailModel()
    fileprivate var modelComments = CommentsModel()
}

// MARK: Flow
final class FlowWhatToDo: BaseFlow {
    fileprivate var models = FlowWhatToDoModels()
    
    override func start() {
        moduleWhatToDoList(.replace)
    }
}

// MARK: Modules
extension FlowWhatToDo {
    
    // Список "Чем заняться"
    fileprivate func moduleWhatToDoList(_ transition: Router.Transition) {
        let module = WhatToDoListView()
        
        module.viewModel.initialize(models.modelList) { module.reload() }
        
        module.emitEvents = { [unowned self] event, model in
            guard let model = model as? WhatToDoModel else { return }
            self.models.modelList = model
            
            switch WhatToDoListViewModel.EventType(rawValue: event) {
            case .onFinish?:
                self.finish()
            case .onWhatToDoPages?:
                // Передаём выбранный тур в детальную модель
                self.models.modelDetail.selectedTour = model.selectedTour
                self.moduleWhatToDoDetail(.push)
            case .onWhatToDoFilter?:
                self.moduleWhatToDoFilter(.present)
            case .none:
                self.eventError(event)
            }
        }
        
        setRootController(module)
        setNavigationController()
    }
    
    // Детальная страница WhatToDo
    fileprivate func moduleWhatToDoDetail(_ transition: Router.Transition) {
        let module = WhatToDoDetailView()
        
        // Передаём именно WhatToDoDetailModel!
        module.viewModel.initialize(models.modelDetail) { module.reload() }
        
        // Скрываем таббар при открытии деталки (по аналогии с Routes)
        SwiftEventBus.post(TabBarCollectionView.eventBusHide)
        
        module.emitEvents = { [unowned self] event, model in
            // Здесь модель уже WhatToDoDetailModel
            if let detailModel = model as? WhatToDoDetailModel {
                self.models.modelDetail = detailModel
            }
            
            switch WhatToDoDetailViewModel.EventType(rawValue: event) {
            case .onFinish?:
                self.finish()
            case .onComments?:
                // TODO: открыть комментарии
                break
            case .onObjectsPage?:
                
                self.moduleWhatToDoDetail(.push)

                
//                // Например, переход на объект внутри "Что делать"
//                if let objectId = self.models.modelDetail.selectedObject?.id {
////                    coordinator.runFlowObject(id: objectId)
//                }
            case .none:
                self.eventError(event)
            }
        }
        
        router.transition(transition, module)
    }
    
    fileprivate func moduleWhatToDoFilter(_ transition: Router.Transition) {
        let module = FilterView()  // ← Твой готовый экран фильтров
        module.viewModel.model = FilterModel()
//        module.viewModel.model = rxData.appliedWhatToDoFilters ?? AppliedWhatToDoFilters()
        module.modalPresentationStyle = .overCurrentContext
        module.modalTransitionStyle = .crossDissolve
        
        module.onApplyFilters = { [weak self]  in
            guard let self = self else { return }
            
            // Сохраняем применённые фильтры глобально (по аналогии с rxData.selectedFiltersRoutesByType)
//            rxData.appliedWhatToDoFilters = filterModel
            
            // Сбрасываем пагинацию и перезагружаем список
            self.models.modelList.page = 1
            self.models.modelList.isLoading = true
            
            SwiftEventBus.post(WhatToDoModel.eventBusReloadFilters)
        }
        
        module.onResetFilters = { [weak self] in
//            rxData.appliedWhatToDoFilters = nil
            self?.models.modelList.page = 1
            SwiftEventBus.post(WhatToDoModel.eventBusReloadFilters)
        }
        
        router.transition(transition, module)
    }
    
    
}
