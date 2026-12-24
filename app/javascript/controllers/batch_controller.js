import { Controller } from "@hotwired/stimulus"
import { FetchRequest } from "request"
import { accountPathPrefix } from "utils/account_path"

export default class extends Controller {
    async add_label(event) {
        event.preventDefault()
        const batchId = event.currentTarget.dataset.batchId
        const labelId = event.currentTarget.dataset.id

        const request = new FetchRequest("POST", `${accountPathPrefix()}/groups/${batchId}/group_labels`, {
            body: JSON.stringify({ id: labelId }),
            responseKind: "turbo-stream",
        })

        await request.perform()
    }

    async remove_label(event) {
        event.preventDefault()
        const batchId = event.currentTarget.dataset.batchId
        const labelId = event.currentTarget.dataset.id

        const request = new FetchRequest("DELETE", `${accountPathPrefix()}/groups/${batchId}/group_labels/${labelId}`, {
            responseKind: "turbo-stream",
        })

        await request.perform()
    }

    async update_bucket({ params }) {
        return this.patchBatch(params.batch, "update/bucket", { bucket: params.bucket })
    }

    async patchBatch(batchId, path, payload) {
        const requestPath = `${accountPathPrefix()}/groups/${batchId}/${path}`

        const request = new FetchRequest("PATCH", requestPath, {
            body: JSON.stringify(payload),
            responseKind: "turbo-stream",
        })

        try {
            await request.perform()
        } catch (error) {
            console.error(`Batch request failed: ${path}`, error)
        }
    }

}