pkgname=aur-yt-tools
pkgver=0.1.0
pkgrel=3
_commit='eb76aed94036824ff8824fcf72e2c188012ddc21'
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
  '42cc92a73cd9a3a50628a81a3ae20d0485adb8410c99221613631e9895337885'
)

package() {
  local source_dir="${srcdir}/${pkgname}-${_commit}"
  make -C "${source_dir}" DESTDIR="${pkgdir}" PREFIX=/usr install
  install -Dm644 "${source_dir}/LICENSE" "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"
}
