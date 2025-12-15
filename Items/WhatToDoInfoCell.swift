

import UIKit
import SnapKit

final class WhatToDoInfoCell: BaseTableCell {
    
    // MARK: - UI
    
    private let containerView = UIView()
    private let tagsContainer = UIView()
    private let stackView = UIStackView()
    private let formatLabel = PaddingLabel()
    private let durationLabel = PaddingLabel()
    private let includedLabel = PaddingLabel()
    private let workModeLabel = PaddingLabel()
    private let footerStack = UIStackView()
    private let priceLabel = UILabel()
    private let buyButton = UIButton(type: .system)
    
    
    // MARK: - Init
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        // Карточка
        containerView.backgroundColor = UIColor(hex: Colors.beige, alpha: 1)
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 5
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(16)
        }
        
        stackView.axis = .vertical
        stackView.spacing = 12
        containerView.addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(16)
            make.left.right.equalToSuperview()
        }
        
        stackView.addArrangedSubview(tagsContainer)
        addSeparator(to: stackView)
        
        formatLabel.font = utils.getFont(15, .light, .geologica)
        formatLabel.insets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        formatLabel.textColor = .black
        stackView.addArrangedSubview(formatLabel)
        addSeparator(to: stackView)
        
        durationLabel.font = utils.getFont(15, .light, .geologica)
        durationLabel.insets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        durationLabel.textColor = .black

        stackView.addArrangedSubview(durationLabel)
        addSeparator(to: stackView)
        
        includedLabel.font = utils.getFont(15, .light, .geologica)
        includedLabel.numberOfLines = 0
        includedLabel.insets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        includedLabel.textColor = .black
        stackView.addArrangedSubview(includedLabel)
        addSeparator(to: stackView)
        
        workModeLabel.font = utils.getFont(15, .light, .geologica)
        workModeLabel.insets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        workModeLabel.textColor = .black
        stackView.addArrangedSubview(workModeLabel)
        addSeparator(to: stackView)
        
        footerStack.axis = .horizontal
        footerStack.alignment = .center
        footerStack.distribution = .equalSpacing
        footerStack.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        footerStack.isLayoutMarginsRelativeArrangement = true
        
        priceLabel.numberOfLines = 2
        priceLabel.font = utils.getFont(18, .bold, .geologica)
        priceLabel.textColor = .black
        footerStack.addArrangedSubview(priceLabel)
        
        buyButton.setTitle("Купить билет", for: .normal)
        buyButton.backgroundColor = UIColor(hex: Colors.orange, alpha: 1)
        buyButton.setTitleColor(.white, for: .normal)
        buyButton.layer.cornerRadius = 8
        buyButton.titleLabel?.font = utils.getFont(18, .regular, .geologica)
        buyButton.contentEdgeInsets = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        footerStack.addArrangedSubview(buyButton)
        
        
        stackView.addArrangedSubview(footerStack)
    }
    
    // MARK: - Configure
    
    
    func configure(with model: Model.WhatToDoDetail) {
        addTags(model.categories.map{$0.name})
        formatLabel.text = "\(model.tourGroupType)"
        durationLabel.text = "\(model.durationFormatted)"
        let includedText = model.included
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .joined(separator: ", ")
        includedLabel.text = includedText
        workModeLabel.text = "\(model.minPrice) P"
        if model.minPrice == "0" {
            priceLabel.text = "Бесплатно"
            buyButton.isHidden = true
        }else {
            priceLabel.text = "Цена от \(model.minPrice) P"
            buyButton.isHidden = false
        }
        
        var finalURLString = model.buyLink.trimmingCharacters(in: .whitespacesAndNewlines)
        if !finalURLString.isEmpty {
            if !finalURLString.hasPrefix("http"), !finalURLString.hasPrefix("mailto:") {
                // Автоматом добавляем https:// если ссылка "голая"
                finalURLString = "https://" + finalURLString
            }
            
            if let urlObj = URL(string: finalURLString) {
                buyButton.addTarget(self, action: #selector(openSocialURL(_:)), for: .touchUpInside)
                objc_setAssociatedObject(buyButton, &AssociatedKeys.contactURL, urlObj, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            }
        }
        
        
    }
    
    private func addTags(_ tags: [String]) {
        tagsContainer.subviews.forEach { $0.removeFromSuperview() }
        
        var currentRow = UIStackView()
        currentRow.axis = .horizontal
        currentRow.spacing = 8
        currentRow.alignment = .leading
        currentRow.distribution = .fill
        tagsContainer.addSubview(currentRow)
        currentRow.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.equalToSuperview().offset(16)
            make.trailing.lessThanOrEqualToSuperview().offset(-16)
        }
        
        var totalWidth: CGFloat = 0
        let maxWidth = UIScreen.main.bounds.width - 64 - 32
        var previousRow: UIStackView? = nil
        
        for tag in tags {
            let label = PaddingLabel()
            label.text = tag
            label.font = .systemFont(ofSize: 12)
            label.textColor = .black
            label.backgroundColor = .white
            label.layer.cornerRadius = 8
            label.layer.masksToBounds = true
            label.setContentHuggingPriority(.required, for: .horizontal)
            label.setContentCompressionResistancePriority(.required, for: .horizontal)
            label.sizeToFit()
            
            let width = label.intrinsicContentSize.width
            
            if totalWidth + width + 8 > maxWidth {
                let newRow = UIStackView()
                newRow.axis = .horizontal
                newRow.spacing = 8
                newRow.alignment = .leading
                newRow.distribution = .fill
                tagsContainer.addSubview(newRow)
                newRow.snp.makeConstraints { make in
                    make.leading.equalToSuperview().offset(16)
                    make.top.equalTo(currentRow.snp.bottom).offset(8)
                    make.trailing.lessThanOrEqualToSuperview().offset(-16)
                }
                previousRow = currentRow
                currentRow = newRow
                totalWidth = 0
            }
            
            let wrapper = UIView()
            wrapper.addSubview(label)
            label.snp.makeConstraints { make in
                make.edges.equalToSuperview()
            }
            wrapper.snp.makeConstraints { make in
                make.width.equalTo(width)
            }
            currentRow.addArrangedSubview(wrapper)
            totalWidth += width + 8
        }
        
        tagsContainer.snp.remakeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.bottom.equalTo(currentRow.snp.bottom)
        }
    }
    
    private func addSeparator(to stackView: UIStackView) {
        let separator = UIView()
        separator.backgroundColor = .white
        stackView.addArrangedSubview(separator)
        separator.snp.makeConstraints { make in
            make.height.equalTo(2.0 / UIScreen.main.scale)
        }
    }
    
    @objc private func openSocialURL(_ sender: UIButton) {
        guard let url = objc_getAssociatedObject(sender, &AssociatedKeys.contactURL) as? URL else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
    
}


// MARK: - UILabel с внутренними отступами

final class PaddingLabel: UILabel {
    var insets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
    
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }
    
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right, height: size.height + insets.top + insets.bottom)
    }
}

private struct AssociatedKeys {
    static var contactURL = "contactURL"
}

struct TourCardModel {
    let tags: [String]
    let format: String
    let duration: String
    let included: String
    let workMode: String
    let workPrice: String
    let price: String
    let type: CardTypes
}

enum CardTypes {
    case event
    case object
}
