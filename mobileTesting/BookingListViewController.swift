//
//  BookingViewController.swift
//  MobileTesting
//
//  Created by MaxTsang on 2025/10/29.
//

import UIKit
import Combine

final class BookingListViewController: UITableViewController {
    
    private let dataManager = BookingDataManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    private let stateLabel = UILabel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindData()
    }
    
    private func setupUI() {
        title = "Booking Details"
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "清除缓存",
            style: .plain,
            target: self,
            action: #selector(clearCache)
        )
        
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.refreshControl = UIRefreshControl()
        tableView.refreshControl?.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        
        stateLabel.font = UIFont.systemFont(ofSize: 12)
        stateLabel.textColor = .secondaryLabel
        stateLabel.textAlignment = .left
        stateLabel.numberOfLines = 1
        stateLabel.text = "状态：加载中..."
        
        updateHeaderView(with: nil)
    }
    
    private func bindData() {
        dataManager.$booking
            .receive(on: DispatchQueue.main)
            .sink { [weak self] booking in
                guard let self = self else { return }
                debugPrint("Current booking data:", booking ?? " no booking")
                self.updateHeaderView(with: booking)
                self.tableView.reloadData()
                self.tableView.refreshControl?.endRefreshing()
            }
            .store(in: &cancellables)
        
        dataManager.$error
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error = error {
                    self?.showError(error)
                }
            }
            .store(in: &cancellables)
        
        dataManager.$dataState
            .compactMap({ $0 })
            .removeDuplicates { lhs, rhs in
                // 基于 shipReference 进行去重
                switch (lhs, rhs) {
                case (.cached(let lhsBooking), .cached(let rhsBooking)):
                    return lhsBooking.shipReference == rhsBooking.shipReference
                case (.fresh(let lhsBooking), .fresh(let rhsBooking)):
                    return lhsBooking.shipReference == rhsBooking.shipReference
                case (.expired(let lhsBooking), .expired(let rhsBooking)):
                    return lhsBooking.shipReference == rhsBooking.shipReference
                case (.empty, .empty):
                    return true
                case (.error(let lhsError), .error(let rhsError)):
                    return lhsError.localizedDescription == rhsError.localizedDescription
                default:
                    return false
                }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                
                switch state {
                case .cached(_):
                    stateLabel.text = "数据源：使用缓存数据"
                case .fresh(_):
                    stateLabel.text = "数据源：使用新数据"
                case .expired(_):
                    stateLabel.text = "数据源：数据已过期"
                case .empty:
                    stateLabel.text = "状态：无数据"
                case .error(let error):
                    stateLabel.text = "状态：加载失败"
                    showError(error)
                }
            }
            .store(in: &cancellables)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        debugPrint("BookingListViewController - viewWillAppear")
        debugPrint("Loading booking data...")
        dataManager.loadBooking()
    }
    
    // 下拉刷新
    @objc private func refreshData() {
        dataManager.loadBooking()
    }
    
    @objc private func clearCache() {
        let alert = UIAlertController(
            title: "确认清除缓存？",
            message: "这将删除本地缓存的 Booking 数据。",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "清除", style: .destructive, handler: { [weak self] _ in
            debugPrint("User confirmed cache clearing")
            debugPrint("Clearing cache...")
            try? self?.dataManager.clearCache()
            self?.stateLabel.text = "缓存已清除"
            self?.updateHeaderView(with: nil)
            self?.tableView.reloadData()
            print("Cache cleared successfully")
        }))
        present(alert, animated: true)
    }
    
    private func updateHeaderView(with booking: Booking?) {
        let headerView = UIView()
        headerView.backgroundColor = UIColor.systemGroupedBackground
        
        let targetWidth = tableView.bounds.width - 32
        var currentY: CGFloat = 12
        
        stateLabel.frame = CGRect(x: 16, y: currentY, width: targetWidth, height: 20)
        headerView.addSubview(stateLabel)
        currentY += 32
        
        if let booking = booking {
            let bookingLabel = UILabel()
            bookingLabel.numberOfLines = 0
            bookingLabel.font = UIFont.systemFont(ofSize: 14)
            bookingLabel.textColor = .label
            bookingLabel.text = """
            Ship Reference: \(booking.shipReference)
            Ship Token: \(booking.shipToken)
            Can Issue Ticket Checking: \(booking.canIssueTicketChecking ? "true" : "false")
            Expiry Time: \(booking.expiryTime)
            Duration: \(booking.duration)
            """
            
            let bookingSize = bookingLabel.sizeThatFits(CGSize(width: targetWidth, height: .greatestFiniteMagnitude))
            bookingLabel.frame = CGRect(x: 16, y: currentY, width: targetWidth, height: bookingSize.height)
            headerView.addSubview(bookingLabel)
            currentY += bookingSize.height + 12
        } else {
            // 无数据时显示提示
            let emptyLabel = UILabel()
            emptyLabel.text = "暂无预订数据"
            emptyLabel.font = UIFont.systemFont(ofSize: 14)
            emptyLabel.textColor = .secondaryLabel
            emptyLabel.textAlignment = .center
            emptyLabel.frame = CGRect(x: 16, y: currentY, width: targetWidth, height: 20)
            headerView.addSubview(emptyLabel)
            currentY += 32
        }
        
        headerView.frame = CGRect(x: 0, y: 0, width: tableView.bounds.width, height: currentY)
        tableView.tableHeaderView = headerView
    }
    
    private func showError(_ error: Error) {
        let alert = UIAlertController(title: "Error",
                                      message: error.localizedDescription,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        return dataManager.booking?.segments.count ?? 0
    }
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard let segment = dataManager.booking?.segments[section] else { return nil }
        return "Segment id: \(segment.id)"
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 3
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        cell.textLabel?.numberOfLines = 0
        guard let segment = dataManager.booking?.segments[indexPath.section] else { return cell }
        let pair = segment.originAndDestinationPair
        
        switch indexPath.row {
        case 0:
            cell.textLabel?.text = """
            Origin:
            \(pair.origin.displayName) (\(pair.origin.code))
            City: \(pair.originCity)
            URL: \(pair.origin.url)
            """
        case 1:
            cell.textLabel?.text = """
            Destination:
            \(pair.destination.displayName) (\(pair.destination.code))
            City: \(pair.destinationCity)
            URL: \(pair.destination.url)
            """
        case 2:
            cell.textLabel?.text = "Route: \(pair.originCity) -> \(pair.destinationCity)"
        default:
            break
        }
        return cell
    }
}
