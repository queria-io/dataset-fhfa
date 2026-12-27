"""FHFA の住宅価格指数（House Price Index）のファイルを取得する。

- annual: 全国・州・都市圏・郡・郵便番号・tract ごとの年次の指数
- master: 全国・地方・州・都市圏の月次と四半期の指数を 1 つにまとめた CSV
"""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from shared.fetch import download

BASE = "https://www.fhfa.gov/hpi/download"
USER_AGENT = "Mozilla/5.0 (compatible; dataset-fhfa)"
FILES = {
    "national.xlsx": "annual/hpi_at_national.xlsx",
    "state.xlsx": "annual/hpi_at_state.xlsx",
    "metropolitan_area.xlsx": "annual/hpi_at_cbsa.xlsx",
    "county.xlsx": "annual/hpi_at_county.xlsx",
    "zip_code_area.xlsx": "annual/hpi_at_zip5.xlsx",
    "tract.csv": "annual/hpi_at_tract.csv",
    "master.csv": "monthly/hpi_master.csv",
}


def fetch_all(out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(4) as executor:
        list(
            executor.map(
                lambda item: download(f"{BASE}/{item[1]}", out / item[0], user_agent=USER_AGENT, timeout=300),
                FILES.items(),
            )
        )
