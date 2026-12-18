import AppKit

open class SearchPanel: KeyPanel {
    public let body = NSView()
    public let actionMenu = ActionMenu()

    public init(header: SearchHeader, footer: ActionFooter) {
        super.init()

        let upper = Hairline(.horizontal)
        let lower = Hairline(.horizontal)
        content.addSubviews(header, upper, body, actionMenu, lower, footer)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: content.topAnchor),
            header.heightAnchor.constraint(equalToConstant: Style.headerHeight),
            upper.bottomAnchor.constraint(equalTo: header.bottomAnchor),
            lower.topAnchor.constraint(equalTo: footer.topAnchor),
            footer.heightAnchor.constraint(equalToConstant: Style.footerHeight),
            footer.bottomAnchor.constraint(equalTo: content.bottomAnchor),
        ])

        for part in [body, actionMenu] {
            NSLayoutConstraint.activate([
                part.topAnchor.constraint(equalTo: header.bottomAnchor),
                part.bottomAnchor.constraint(equalTo: footer.topAnchor),
            ])
        }

        for part in [header, upper, body, actionMenu, lower, footer] {
            NSLayoutConstraint.activate([
                part.leadingAnchor.constraint(equalTo: content.leadingAnchor),
                part.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            ])
        }

        actionMenu.onClose = { [unowned header] in header.focus() }
    }
}
