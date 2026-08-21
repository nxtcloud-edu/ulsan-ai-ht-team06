import React, { useEffect, useState, useRef, useCallback } from "react";
import { useNavigate } from "react-router-dom";
import { api } from "../../lib/api";
import { Karaoke } from "../../lib/types";
import { Card } from "../../components/Card";
import { Badge } from "../../components/Badge";
import { Skeleton } from "../../components/Skeleton";
import { BottomSheet } from "../../components/BottomSheet";
import { Button } from "../../components/Button";

const DEFAULT_LAT = 35.5384;
const DEFAULT_LNG = 129.3114;
const KAKAO_KEY = import.meta.env.VITE_KAKAO_JS_KEY || "";

export default function HomePage() {
  const navigate = useNavigate();
  const [venues, setVenues] = useState<Karaoke[]>([]);
  const [loading, setLoading] = useState(true);
  const [mapFailed, setMapFailed] = useState(!KAKAO_KEY);
  const [selectedVenue, setSelectedVenue] = useState<Karaoke | null>(null);
  const [center, setCenter] = useState({ lat: DEFAULT_LAT, lng: DEFAULT_LNG });
  const [mapReady, setMapReady] = useState(false);
  const centerRef = useRef({ lat: DEFAULT_LAT, lng: DEFAULT_LNG });
  const mapRef = useRef<HTMLDivElement>(null);
  const mapInstance = useRef<unknown>(null);
  const markersRef = useRef<unknown[]>([]);
  const overlaysRef = useRef<unknown[]>([]);

  const fetchVenues = useCallback(async (lat: number, lng: number) => {
    setLoading(true);
    try {
      const data = await api.get<Karaoke[]>(`/api/karaokes?lat=${lat}&lng=${lng}`);
      setVenues(data);
    } catch {
      setVenues([]);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    // Fetch immediately with the default centre so the page never blocks on the
    // geolocation permission prompt. Geolocation only refines the result.
    fetchVenues(DEFAULT_LAT, DEFAULT_LNG);

    if (navigator.geolocation) {
      navigator.geolocation.getCurrentPosition(
        (pos) => {
          centerRef.current = { lat: pos.coords.latitude, lng: pos.coords.longitude };
          setCenter({ lat: pos.coords.latitude, lng: pos.coords.longitude });
          fetchVenues(pos.coords.latitude, pos.coords.longitude);
        },
        () => {
          // Denied or unavailable: the default-centre result already loaded.
        },
        { timeout: 5000 }
      );
    }
  }, [fetchVenues]);

  // Kakao map initialization
  useEffect(() => {
    if (mapFailed || !KAKAO_KEY) {
      setMapFailed(true);
      return;
    }

    let cancelled = false;
    let rafId = 0;
    const timeout = setTimeout(() => {
      if (!mapInstance.current) setMapFailed(true);
    }, 12000);

    const script = document.createElement("script");
    script.src = `https://dapi.kakao.com/v2/maps/sdk.js?appkey=${KAKAO_KEY}&autoload=false`;
    script.async = true;
    script.onerror = () => { if (!cancelled) setMapFailed(true); };
    document.head.appendChild(script);

    script.onload = () => {
      if (cancelled) return;
      const kakao = (window as unknown as Record<string, unknown>).kakao as {
        maps: {
          load: (cb: () => void) => void;
          Map: new (el: HTMLElement, opts: unknown) => unknown;
          LatLng: new (lat: number, lng: number) => unknown;
          Marker: new (opts: unknown) => unknown;
          CustomOverlay: new (opts: unknown) => unknown;
          event: { addListener: (target: unknown, type: string, cb: () => void) => void };
        };
      } | undefined;

      if (!kakao?.maps) { setMapFailed(true); return; }

      kakao.maps.load(() => {
        // The map container may not be mounted yet (initial skeleton). Wait for
        // the ref instead of bailing out, otherwise the timeout below would
        // permanently flip the page into the fallback list.
        const tryInit = () => {
          if (cancelled) return;
          if (!mapRef.current) {
            rafId = requestAnimationFrame(tryInit);
            return;
          }
          clearTimeout(timeout);
          const latlng = new kakao.maps.LatLng(centerRef.current.lat, centerRef.current.lng);
          const map = new kakao.maps.Map(mapRef.current, {
            center: latlng,
            level: 5,
          });
          mapInstance.current = map;
          setMapReady(true);
        };
        tryInit();
      });
    };

    return () => {
      cancelled = true;
      if (rafId) cancelAnimationFrame(rafId);
      clearTimeout(timeout);
      script.remove();
      mapInstance.current = null;
      setMapReady(false);
    };
  }, [mapFailed]);

  // Recentre without recreating the map when geolocation resolves.
  useEffect(() => {
    if (!mapReady || !mapInstance.current) return;
    const kakao = (window as unknown as Record<string, unknown>).kakao as {
      maps: { LatLng: new (lat: number, lng: number) => unknown };
    } | undefined;
    if (!kakao?.maps) return;
    (mapInstance.current as { setCenter: (l: unknown) => void }).setCenter(
      new kakao.maps.LatLng(center.lat, center.lng)
    );
  }, [center.lat, center.lng, mapReady]);

  // Update markers when venues change and map is ready
  useEffect(() => {
    if (mapFailed || !mapInstance.current || venues.length === 0) return;
    const kakao = (window as unknown as Record<string, unknown>).kakao as {
      maps: {
        LatLng: new (lat: number, lng: number) => unknown;
        Marker: new (opts: unknown) => { setMap: (m: unknown) => void };
        CustomOverlay: new (opts: unknown) => { setMap: (m: unknown) => void };
        event: { addListener: (target: unknown, type: string, cb: () => void) => void };
      };
    } | undefined;
    if (!kakao?.maps) return;

    // Clear old markers/overlays
    markersRef.current.forEach((m) => (m as { setMap: (v: null) => void }).setMap(null));
    overlaysRef.current.forEach((o) => (o as { setMap: (v: null) => void }).setMap(null));
    markersRef.current = [];
    overlaysRef.current = [];

    venues.forEach((v) => {
      const pos = new kakao.maps.LatLng(v.lat, v.lng);
      const marker = new kakao.maps.Marker({ position: pos, map: mapInstance.current });
      markersRef.current.push(marker);

      const content = document.createElement("div");
      content.innerHTML = `<div style="padding:4px 8px;background:#FEE500;border-radius:8px;font-size:11px;font-weight:600;white-space:nowrap;color:#191600;transform:translateY(-40px);">1,000원에 ${v.songs_per_1000}곡</div>`;
      const overlay = new kakao.maps.CustomOverlay({
        position: pos,
        content,
        map: mapInstance.current,
        yAnchor: 1,
      });
      overlaysRef.current.push(overlay);

      kakao.maps.event.addListener(marker, "click", () => {
        setSelectedVenue(v);
      });
    });
  }, [venues, mapFailed, mapReady]);

  const handleImgError = (e: React.SyntheticEvent<HTMLImageElement>) => {
    e.currentTarget.src = "/venues/venue-01.webp";
    e.currentTarget.onerror = null;
  };

  if (loading && venues.length === 0) {
    return (
      <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
        {[1, 2, 3].map((i) => (
          <Skeleton key={i} height="100px" />
        ))}
      </div>
    );
  }

  return (
    <div>
      {/* Map or fallback */}
      {!mapFailed ? (
        <div
          ref={mapRef}
          style={{
            width: "100%",
            height: "260px",
            borderRadius: "16px",
            overflow: "hidden",
            marginBottom: "16px",
            background: "#eee",
          }}
        />
      ) : (
        <div
          style={{
            background: "#fff3cd",
            borderRadius: "12px",
            padding: "12px 16px",
            marginBottom: "16px",
            fontSize: "13px",
            color: "#856404",
          }}
        >
          📍 지도를 불러올 수 없습니다. 목록에서 노래방을 선택하세요.
        </div>
      )}

      {/* Venue list (always shown for fallback; also visible below map) */}
      <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
        {venues.map((v) => (
          <Card key={v.id} onClick={() => navigate(`/karaoke/${v.id}`)}>
            <div style={{ display: "flex", gap: "12px" }}>
              <img
                src={v.thumbnail}
                alt={v.name}
                onError={handleImgError}
                style={{
                  width: "72px",
                  height: "72px",
                  borderRadius: "12px",
                  objectFit: "cover",
                  flexShrink: 0,
                  background: "#f0f0f0",
                }}
              />
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontWeight: 600, fontSize: "15px", marginBottom: "4px", color: "#191600" }}>
                  {v.name}
                </div>
                <div style={{ fontSize: "12px", color: "#888", marginBottom: "6px" }}>
                  {v.address}
                </div>
                <div style={{ display: "flex", gap: "6px", flexWrap: "wrap", alignItems: "center" }}>
                  <Badge>1,000원에 {v.songs_per_1000}곡</Badge>
                  {v.distance_km !== undefined && (
                    <span style={{ fontSize: "12px", color: "#888" }}>{v.distance_km}km</span>
                  )}
                  {v.available_rooms !== undefined && (
                    <span style={{ fontSize: "12px", color: v.available_rooms > 0 ? "#16a34a" : "#e53e3e" }}>
                      {v.available_rooms > 0 ? `${v.available_rooms}실 이용가능` : "만실"}
                    </span>
                  )}
                </div>
              </div>
            </div>
          </Card>
        ))}
      </div>

      {/* Bottom sheet for map marker selection */}
      <BottomSheet
        open={!!selectedVenue}
        onClose={() => setSelectedVenue(null)}
        title={selectedVenue?.name}
      >
        {selectedVenue && (
          <div>
            <p style={{ fontSize: "14px", color: "#666", margin: "0 0 8px" }}>
              {selectedVenue.address}
            </p>
            <div style={{ display: "flex", gap: "8px", marginBottom: "12px", flexWrap: "wrap" }}>
              <Badge>1,000원에 {selectedVenue.songs_per_1000}곡</Badge>
              {selectedVenue.distance_km !== undefined && (
                <Badge bg="#f0f0f0" color="#555">{selectedVenue.distance_km}km</Badge>
              )}
              {selectedVenue.available_rooms !== undefined && (
                <Badge bg={selectedVenue.available_rooms > 0 ? "#dcfce7" : "#fee2e2"} color={selectedVenue.available_rooms > 0 ? "#166534" : "#991b1b"}>
                  {selectedVenue.available_rooms > 0 ? `${selectedVenue.available_rooms}실 이용가능` : "만실"}
                </Badge>
              )}
            </div>
            <Button fullWidth onClick={() => navigate(`/karaoke/${selectedVenue.id}`)}>
              상세보기
            </Button>
          </div>
        )}
      </BottomSheet>
    </div>
  );
}
