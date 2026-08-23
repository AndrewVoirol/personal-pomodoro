import SwiftUI

public struct PenaltyBannerView: View {
    @ObservedObject var timer: TimerManager
    
    public var body: some View {
        VStack(spacing: 8) {
            if timer.penaltyState.isPenaltyActive {
                // ACTIVE PENALTY CARD
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                            .font(.system(size: 13, weight: .bold))
                        
                        Text("Snooze Penalty Incurred! (x\(timer.penaltyState.snoozeCount))")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.red)
                        
                        Spacer()
                    }
                    
                    if let challenge = timer.penaltyState.activeChallenge {
                        HStack(alignment: .center, spacing: 10) {
                            Image(systemName: challenge.iconName)
                                .font(.system(size: 22))
                                .foregroundColor(.red)
                                .frame(width: 32, height: 32)
                                .background(Color.red.opacity(0.12))
                                .clipShape(Circle())
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(challenge.title)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.primary)
                                
                                Text(challenge.detail)
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                            
                            Spacer()
                            
                            Text(challenge.repsOrDuration)
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(.red)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.red.opacity(0.15))
                                .cornerRadius(6)
                        }
                        .padding(8)
                        .background(Color.red.opacity(0.06))
                        .cornerRadius(8)
                    }
                    
                    if timer.penaltyType == .breakTax || timer.penaltyType == .maximumDiscipline {
                        Text("⏳ Next break duration will be cut by 50%.")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.orange)
                    }
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.red.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.red.opacity(0.3), lineWidth: 1)
                        )
                )
            } else {
                // SNOOZE ALLOWANCE INDICATOR
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "bed.double")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        
                        Text("Snoozes used:")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    // Dot indicators for free snoozes
                    HStack(spacing: 4) {
                        ForEach(0..<timer.penaltyState.maxFreeSnoozes, id: \.self) { index in
                            Circle()
                                .fill(index < timer.penaltyState.snoozeCount ? Color.orange : Color.secondary.opacity(0.2))
                                .frame(width: 8, height: 8)
                        }
                    }
                    
                    Spacer()
                    
                    if timer.penaltyState.snoozeCount == timer.penaltyState.maxFreeSnoozes {
                        Text("⚠️ Next snooze triggers penalty!")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.orange)
                    } else {
                        Text("\(timer.penaltyState.snoozeAllowanceRemaining) free remaining")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.secondary.opacity(0.06))
                .cornerRadius(8)
            }
        }
    }
}
