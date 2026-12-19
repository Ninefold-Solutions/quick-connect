import { Controller } from "@hotwired/stimulus"
import { FetchRequest } from "request"
import { accountPathPrefix } from "utils/account_path"

export default class extends Controller {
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