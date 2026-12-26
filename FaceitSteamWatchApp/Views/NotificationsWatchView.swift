import SwiftUI
import WatchKit

struct NotificationsWatchView: View {
    @EnvironmentObject private var viewModel: DashboardViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 7) {
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(FaceitTheme.accentRed)
                        .frame(width: 3, height: 14)

                    Text("УВЕДОМЛЕНИЯ")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .tracking(0.6)
                        .foregroundColor(FaceitTheme.textPrimary)

                    Spacer()

                    if viewModel.unreadNotificationsCount > 0 {
                        Text("\(viewModel.unreadNotificationsCount)")
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1)
                            .background(FaceitTheme.accentRed)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 4)

                if viewModel.snapshot.notifications.isEmpty {
                    VStack(spacing: 6) {
                        Image(systemName: "bell.slash.fill")
                            .font(.title3)
                            .foregroundColor(FaceitTheme.textTertiary)
                        Text("Новых событий нет")
                            .font(.system(size: 11, design: .rounded))
                            .foregroundColor(FaceitTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .faceitCard(cornerRadius: 14, padding: 14)
                } else {
                    ForEach(viewModel.snapshot.notifications) { item in
                        alertRow(item)
                    }

                    Button {
                        WKInterfaceDevice.current().play(.click)
                        viewModel.markAllNotificationsRead()
                    } label: {
                        Text("Прочитать все")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(FaceitTheme.surfaceElevated)
                            .foregroundColor(FaceitTheme.accentRed)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 8)
        }
        .background(FaceitTheme.background.ignoresSafeArea())
    }

    private func alertRow(_ item: WatchNotificationItem) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: item.category.iconName)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(item.category.tintColor)
                .frame(width: 22, height: 22)
                .background(item.category.tintColor.opacity(0.15))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(item.title)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(FaceitTheme.textPrimary)
                        .lineLimit(1)

                    Spacer()

                    if !item.isRead {
                        Circle()
                            .fill(FaceitTheme.accentRed)
                            .frame(width: 6, height: 6)
                    }
                }

                Text(item.body)
                    .font(.system(size: 10, design: .rounded))
                    .foregroundColor(FaceitTheme.textSecondary)
                    .lineLimit(2)

                Text(item.relativeTime)
                    .font(.system(size: 9, design: .rounded))
                    .foregroundColor(FaceitTheme.textTertiary)
            }
        }
        .faceitCard(accentBorder: !item.isRead, cornerRadius: 12, padding: 8)
    }
}
