import { useState, useEffect } from "react";
import { api } from "../../lib/api";
import { OwnerDashboard, TimelineEntry } from "../../lib/types";
import { StatCard, Card, BarChart, Skeleton } from "../../components";

function formatKRW(value: number): string {
  return value.toLocaleString("ko-KR") + "원";
}

export default function OwnerPage() {
  const [data, setData] = useState<OwnerDashboard | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchDashboard = async () => {
      try {
        const result = await api.get<OwnerDashboard>("/api/owner/dashboard");
        setData(result);
      } catch {
        // ignore
      } finally {
        setLoading(false);
      }
    };
    fetchDashboard();
  }, []);

  if (loading) {
    return (
      <div style={{ padding: "20px", display: "flex", flexDirection: "column", gap: "16px" }}>
        <Skeleton height="80px" />
        <Skeleton height="80px" />
        <Skeleton height="200px" />
      </div>
    );
  }

  if (!data) {
    return (
      <div style={{ padding: "20px", textAlign: "center", color: "#888" }}>
        데이터를 불러올 수 없습니다.
      </div>
    );
  }

  // Group timeline by room
  const timelineByRoom: Record<string, TimelineEntry[]> = {};
  for (const entry of data.today_timeline) {
    const key = entry.room_name;
    if (!timelineByRoom[key]) timelineByRoom[key] = [];
    timelineByRoom[key].push(entry);
  }

  return (
    <div style={{ padding: "20px", display: "flex", flexDirection: "column", gap: "20px" }}>
      <h2 style={{ fontSize: "18px", fontWeight: 700, margin: 0 }}>📊 업주 대시보드</h2>

      {/* KPI Cards */}
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "10px" }}>
        <StatCard label="오늘 예약 수" value={data.today_reservation_count} />
        <StatCard label="점유율" value={`${(data.occupancy_rate * 100).toFixed(1)}%`} />
        <StatCard label="7일 평균 점수" value={data.avg_score_7d !== null ? data.avg_score_7d.toFixed(1) : "—"} />
        <StatCard label="7일 총 플레이" value={data.total_plays_7d} />
      </div>

      {/* Top 10 Songs */}
      <Card>
        <div style={{ fontSize: "14px", fontWeight: 700, marginBottom: "12px" }}>🎵 인기곡 TOP 10</div>
        <div style={{ overflowX: "auto" }}>
          <table style={{ width: "100%", borderCollapse: "collapse", fontSize: "12px" }}>
            <thead>
              <tr style={{ borderBottom: "1px solid #E0E0E0" }}>
                <th style={{ padding: "8px 4px", textAlign: "left", color: "#888", fontWeight: 600 }}>#</th>
                <th style={{ padding: "8px 4px", textAlign: "left", color: "#888", fontWeight: 600 }}>번호</th>
                <th style={{ padding: "8px 4px", textAlign: "left", color: "#888", fontWeight: 600 }}>제목</th>
                <th style={{ padding: "8px 4px", textAlign: "left", color: "#888", fontWeight: 600 }}>아티스트</th>
                <th style={{ padding: "8px 4px", textAlign: "right", color: "#888", fontWeight: 600 }}>횟수</th>
                <th style={{ padding: "8px 4px", textAlign: "right", color: "#888", fontWeight: 600 }}>평균</th>
              </tr>
            </thead>
            <tbody>
              {data.top_songs.map((song) => (
                <tr key={song.rank} style={{ borderBottom: "1px solid #F5F5F5" }}>
                  <td style={{ padding: "8px 4px", fontWeight: 700 }}>{song.rank}</td>
                  <td style={{ padding: "8px 4px", color: "#666" }}>{song.song_number}</td>
                  <td style={{ padding: "8px 4px", fontWeight: 600, maxWidth: "100px", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>{song.title}</td>
                  <td style={{ padding: "8px 4px", color: "#666", maxWidth: "80px", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap" }}>{song.artist}</td>
                  <td style={{ padding: "8px 4px", textAlign: "right", fontWeight: 600 }}>{song.play_count}</td>
                  <td style={{ padding: "8px 4px", textAlign: "right", color: "#666" }}>{song.avg_score.toFixed(1)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Card>

      {/* Revenue by hour chart */}
      <Card>
        <div style={{ fontSize: "14px", fontWeight: 700, marginBottom: "4px" }}>💰 시간대별 추정 매출</div>
        <div style={{ fontSize: "11px", color: "#888", marginBottom: "12px" }}>
          추정 코인 매출 (실제 정산 금액이 아님)
        </div>
        <BarChart
          data={data.revenue_by_hour.map((r) => ({
            label: String(r.hour),
            value: r.estimated_revenue,
          }))}
          maxHeight={140}
          barColor="#FEE500"
        />
        <div style={{ display: "flex", justifyContent: "space-between", marginTop: "8px", fontSize: "11px", color: "#888" }}>
          <span>0시</span>
          <span>12시</span>
          <span>23시</span>
        </div>
      </Card>

      {/* Daily scores chart */}
      <Card>
        <div style={{ fontSize: "14px", fontWeight: 700, marginBottom: "12px" }}>📈 7일 활동</div>
        <BarChart
          data={data.daily_scores.map((d) => ({
            label: d.date.slice(5),
            value: d.play_count,
          }))}
          maxHeight={100}
          barColor="#81C784"
          label="플레이 수"
        />
        <div style={{ marginTop: "12px" }}>
          <BarChart
            data={data.daily_scores.map((d) => ({
              label: d.date.slice(5),
              value: d.avg_score !== null ? d.avg_score : 0,
            }))}
            maxHeight={80}
            barColor="#64B5F6"
            label="평균 점수"
          />
        </div>
      </Card>

      {/* Today timeline grouped by room */}
      <Card>
        <div style={{ fontSize: "14px", fontWeight: 700, marginBottom: "12px" }}>🕐 오늘 타임라인</div>
        {Object.keys(timelineByRoom).length === 0 ? (
          <div style={{ color: "#888", fontSize: "13px", textAlign: "center", padding: "16px" }}>
            오늘 예약이 없습니다.
          </div>
        ) : (
          Object.entries(timelineByRoom).map(([roomName, entries]) => (
            <div key={roomName} style={{ marginBottom: "16px" }}>
              <div style={{ fontSize: "13px", fontWeight: 700, color: "#444", marginBottom: "8px", paddingBottom: "4px", borderBottom: "1px solid #F0F0F0" }}>
                🚪 {roomName}
              </div>
              {entries.map((entry) => (
                <div
                  key={entry.reservation_id}
                  style={{
                    display: "flex",
                    justifyContent: "space-between",
                    alignItems: "center",
                    padding: "8px 0",
                    borderBottom: "1px solid #FAFAFA",
                    fontSize: "13px",
                  }}
                >
                  <div>
                    <span style={{ fontWeight: 600 }}>{entry.nickname}</span>
                    <span style={{ color: "#888", marginLeft: "8px" }}>
                      {entry.start_hour}:00-{entry.end_hour}:00
                    </span>
                  </div>
                  <div style={{ display: "flex", alignItems: "center", gap: "8px" }}>
                    <span style={{ fontSize: "12px", color: "#666" }}>{entry.party_size}명</span>
                    <span style={{
                      fontSize: "11px",
                      padding: "2px 8px",
                      borderRadius: "8px",
                      background: entry.status === "booked" ? "#E8F5E9" : "#F5F5F5",
                      color: entry.status === "booked" ? "#2E7D32" : "#888",
                    }}>
                      {entry.status === "booked" ? "예약" : entry.status}
                    </span>
                  </div>
                </div>
              ))}
            </div>
          ))
        )}
      </Card>
    </div>
  );
}
