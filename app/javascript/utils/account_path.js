export function accountPathPrefix() {
    const firstSegment = window.location.pathname.split("/")[1]

    if (/^\d+$/.test(firstSegment)) return `/${firstSegment}`

    return ""
}
