pkgname=aur-yt-tools
pkgver=0.1.0
pkgrel=2
_commit='5d0308374233256123f49ef834149a2d10373319'
pkgdesc='yt-dlp wrapper suite (yt-audio, yt-audio-playlist, yt-video, yt-video-playlist, yt-x, yt-dlp-music-postprocess)'
arch=('any')
url='https://github.com/robert-flo/aur-yt-tools'
license=('MIT')
options=('!debug')
depends=('bash' 'yt-dlp' 'ffmpeg' 'aria2' 'deno' 'python' 'python-curl_cffi' 'python-mutagen' 'python-secretstorage')
source=(
  "${pkgname}-${_commit}.tar.gz::${url}/archive/${_commit}.tar.gz"
)
sha256sums=(
  'e218c52b7369f2f29543ee17d79bd6371a97e38959dda75b2246fe0a3aa666ff'
)

package() {
  local source_dir="${srcdir}/${pkgname}-${_commit}"
  make -C "${source_dir}" DESTDIR="${pkgdir}" PREFIX=/usr/local install
  install -Dm644 "${source_dir}/LICENSE" "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"
}
