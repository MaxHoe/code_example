

import UIKit
import PromiseKit
import SwiftEventBus


final class WhatToDoDetailView: BaseController {
        
    var currentlyPlayingIndexPath: IndexPath? = nil
    private var expandedStates: [Int: Bool] = [:]

    // MARK: viewModel
    public var viewModel = WhatToDoDetailViewModel()
    
    
    // MARK: ovveride
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        UIApplication.shared.beginReceivingRemoteControlEvents()

    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        LocalAudioPlayerModifed.shared.player?.replaceCurrentItem(with: nil)
        LocalAudioPlayerModifed.shared.status = LocalAudioPlayerModifed.Status.stopped
        LocalAudioPlayerModifed.shared.onStatusChanged?(LocalAudioPlayerModifed.Status.stopped)
        LocalAudioPlayerModifed.shared.currentTime = 0.0
        LocalAudioPlayerModifed.shared.player = nil
        UIApplication.shared.endReceivingRemoteControlEvents()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        reloadRealmData()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        renderUI()
        bindUI()
        navigationController?.interactivePopGestureRecognizer?.delegate = nil
    }
    
}

// MARK: Private

extension WhatToDoDetailView {
    
    fileprivate func renderUI() {
        
        
        view.addSubview(bodyTable)
        bodyTable.delegate = self
        bodyTable.dataSource = self
        //new
        bodyTable.register(WhatToDoInfoCell.self)
        bodyTable.register(GroupTitleCell.self)
        bodyTable.register(RoutesHeaderTableCell.self)
        bodyTable.register(RoutesHeaderImageCell.self)
        bodyTable.register(SpaceCell.self)
        bodyTable.register(RouteSummaryInfoTableCell.self)
        bodyTable.register(ProgramTableCell.self)
        bodyTable.register(CollapsibleCell.self)
        bodyTable.register(WhatDoingTableCell.self)
        //old
        bodyTable.register(RoutesAudioTableCell.self)
        bodyTable.register(RoutesGalleryTableCell.self)
        bodyTable.register(RoutesTitleTableCell.self)
        bodyTable.register(RoutesCommentsTableCell.self)
        bodyTable.register(RoutesAboutTableCell.self)
        bodyTable.register(RoutesSubTitleTableCell.self)
        bodyTable.register(RoutesPartTableCell.self)
        bodyTable.register(RoutesMapTableCell.self)
        bodyTable.register(RoutesBottomCommentTableCell.self)
        bodyTable.register(RoutesSIngleCommentTableCell.self)
        bodyTable.register(RoutesCreateCommentTableCell.self)
        bodyTable.snp.makeConstraints { (make) in
            make.top.equalTo(view.safeArea.top)
            make.bottom.equalTo(0)
            make.left.equalTo(0)
            make.right.equalTo(0)
        }
        bodyTable.rowHeight = UITableView.automaticDimension
        bodyTable.estimatedRowHeight = 200
        
        // MARK: buttonBack

    }
    
    fileprivate func bindUI() {
        SwiftEventBus.onMainThread(self, name: WhatToDoModel.eventBus) { [weak self] _ in
            self?.reloadRealmData()
        }
    }
    
    fileprivate func reloadRealmData() {
        viewModel.loadRealmData()
        reload()
    }
    
    func getViewIndexInTableView(tableView: UITableView, view: UIView) -> IndexPath? {
         let pos = view.convert(CGPoint.zero, to: tableView)
         return tableView.indexPathForRow(at: pos)
     }
    
}

// MARK: Public

extension WhatToDoDetailView {
    
}

// MARK: Factory

extension WhatToDoDetailView: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch viewModel.realmData[indexPath.row] {
        case let cellTypeSpace as WhatToDoDetailViewModel.CellTypeSpace:
            return cellTypeSpace.height
        case let cellTypeSimple as String:
            switch cellTypeSimple {
            case "HeaderPhoto":
                return 257
            default:
                return UITableView.automaticDimension
            }
        default:
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.realmData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        switch viewModel.realmData[indexPath.row] {
        case let cellTypeSimple as String:
            switch cellTypeSimple {
            case "Simillar":
                let cell = reuse(tableView, indexPath, "WhatDoingTableCell") as? WhatDoingTableCell
                cell?.initialize(routes: viewModel.model.selectedTour.otherEvents, type: .otherWhatDoing)
                cell?.onTap = { [unowned self] object in
                    self.viewModel.loadWhatToDo(id: object.id) {
                        self.emitEvents?(WhatToDoDetailViewModel.EventType.onObjectsPage.rawValue, self.viewModel.model)
                    }
                }
                return cell!
                
            case "ShortInfo":
                let cell = reuse(tableView, indexPath, "WhatToDoInfoCell") as? WhatToDoInfoCell
                cell?.configure(with: viewModel.model.selectedTour)
                return cell!
            case "SummaryInfo":
                let cell = reuse(tableView, indexPath, "RouteSummaryInfoTableCell") as? RouteSummaryInfoTableCell
//                cell?.initialize(route: viewModel.route)
                return cell!
            case "Header":
                let cell = reuse(tableView, indexPath, "RoutesHeaderTableCell") as? RoutesHeaderTableCell
                cell?.initialize(title: viewModel.model.selectedTour.name, description: viewModel.model.selectedTour.previewText)
                return cell!
            case "HeaderPhoto":
                let cell = reuse(tableView, indexPath, "RoutesHeaderImageCell") as? RoutesHeaderImageCell
                cell?.initialize(tour: viewModel.model.selectedTour)
                return cell!
            case "Gallery":
                let cell = reuse(tableView, indexPath, "RoutesGalleryTableCell") as? RoutesGalleryTableCell
                cell?.initialize(tour: viewModel.model.selectedTour)
                cell?.buttonBuy.onTap = { [unowned self] in
                }
                return cell!
            case "Title":
                let cell = reuse(tableView, indexPath, "RoutesTitleTableCell") as? RoutesTitleTableCell
                cell?.initialize(title: viewModel.model.selectedTour.name, city: viewModel.model.selectedTour.city?.name ?? "")
                return cell!
            case "Rating1":
                let cell = reuse(tableView, indexPath, "RoutesCommentsTableCell") as? RoutesCommentsTableCell
                cell?.buttonFavorite.onTap = { [unowned self] in
                    if !user.isAutorized {
                        router.popToRoot()
                        coordinator.runFlowAuth()
                        return
                    }
                    rxData.toggleFavorite(id: viewModel.model.selectedTour.id, type: .tours, completion: {
                        tableView.reloadRows(at: [indexPath], with: .none)
                        SwiftEventBus.post(RoutesModel.eventBus)
                        SwiftEventBus.post(HomeModel.eventBus)
                        SwiftEventBus.post(CityModel.eventBus)
                    })
                }
                return cell!
            case "DetailText":
                let cell = reuse(tableView, indexPath, "RoutesAboutTableCell") as? RoutesAboutTableCell
                cell?.configure(with: viewModel.model.selectedTour)
                return cell!
            case "Rating2":
                let cell = reuse(tableView, indexPath, "RoutesBottomCommentTableCell") as? RoutesBottomCommentTableCell
                return cell!
            case "CommentMake":
                let cell = reuse(tableView, indexPath, "RoutesCreateCommentTableCell") as? RoutesCreateCommentTableCell
                cell?.initialize()
                cell?.buttonCreate.onTap = { [unowned self] in
                    switch user.isAutorized {
                    case true:
                        self.emitEvents?(WhatToDoDetailViewModel.EventType.onComments.rawValue, self.viewModel.model)
                    case false:
                        router.popToRoot()
                        coordinator.runFlowAuth()
                    }
                }
                return cell!
            default: return bodyTable.empty
            }
        case let cellTypeSpace as WhatToDoDetailViewModel.CellTypeSpace:
                let cell = reuse(tableView, indexPath, "SpaceCell") as? SpaceCell
                cell?.initialize(height: cellTypeSpace.height)
            return cell!
        case let cellTypeSubTitle as WhatToDoDetailViewModel.CellTypeSubTitle:
            let cell = reuse(tableView, indexPath, "RoutesSubTitleTableCell") as? RoutesSubTitleTableCell
            cell?.initialize(title: cellTypeSubTitle.text)
            return cell!
        case let cellTypeObject as WhatToDoDetailViewModel.CellTypeObject:
            let cell = reuse(tableView, indexPath, "RoutesPartTableCell") as? RoutesPartTableCell
            let subTitle = "\(cellTypeObject.distance)    \(cellTypeObject.time)"
            cell?.initialize(color: cellTypeObject.color, text: cellTypeObject.text, subText: subTitle, isLast: cellTypeObject.isLast)
            return cell!
        case let comment as Model.Comment:
            let cell = reuse(tableView, indexPath, "RoutesSIngleCommentTableCell") as? RoutesSIngleCommentTableCell
            cell?.initialize(comment: comment)
            return cell!
        case let headerTitle as WhatToDoDetailViewModel.CellTypeGroupHeader:
            let cell = reuse(tableView, indexPath, "GroupTitleCell") as? GroupTitleCell
            cell?.initialize(header: headerTitle)
            return cell!

            
        default: return bodyTable.empty
        }

    }
    
    func stopCurrentlyPlaying() {
        if let currentSong = LocalAudioPlayerModifed.shared.currentlyPlaying() {
            LocalAudioPlayerModifed.shared.endPlaying()
            if let indexStop = currentlyPlayingIndexPath {
                if let cell = bodyTable.cellForRow(at: indexStop) as? RoutesAudioTableCell {
                    changeButtonImage(cell.buttonPlayPause, play: true)
                    cell.slider.setValue(0, animated: true)
                }
            }
        }
    }
    
    func changeButtonImage(_ button: UIButton, play: Bool) {
        UIView.transition(with: button, duration: 0.4,
                          options: .transitionCrossDissolve, animations: {
            if play {
                button.setImage(R.image.iconPlayerPlay(), for: .normal)
            }else {
                button.setImage(R.image.iconPlayerPause(), for: .normal)
            }
        }, completion: nil)
    }
}
