import { z } from 'zod'
import type { EntityManager } from '@mikro-orm/postgresql'
import { getAuthFromRequest } from '@open-mercato/shared/lib/auth/server'
import { createRequestContainer } from '@open-mercato/shared/lib/di/container'
import { readJsonSafe } from '@open-mercato/shared/lib/http/readJsonSafe'
import type { CommandBus, CommandRuntimeContext } from '@open-mercato/shared/lib/commands'
import type { OpenApiRouteDoc } from '@open-mercato/shared/lib/openapi'
import { resolveOrganizationScopeForRequest } from '@open-mercato/core/modules/directory/utils/organizationScope'
import { processOperation, pushRequestSchema, type PushResult } from '../../lib/push'
import { makeHasFeatures } from '../../lib/features'

// Authentication only: each adapter declares writeFeatures (checked per operation in the
// sync core, `rejected` FORBIDDEN) and the OM commands enforce their own ACL as well.
export const metadata = {
  POST: { requireAuth: true },
}

function requestError(status: number, code: string, message: string, details?: unknown) {
  return Response.json({ error: { code, message, ...(details ? { details } : {}) } }, { status })
}

export async function POST(req: Request) {
  const auth = await getAuthFromRequest(req)
  if (!auth?.tenantId || !auth.sub) return requestError(401, 'UNAUTHORIZED', 'Authentication required')

  const parsed = pushRequestSchema.safeParse(await readJsonSafe(req))
  if (!parsed.success) return requestError(400, 'VALIDATION_ERROR', 'Invalid push request', parsed.error.issues)

  const container = await createRequestContainer()
  let organizationScope = null
  try {
    organizationScope = await resolveOrganizationScopeForRequest({ container, auth, request: req })
  } catch {
    organizationScope = null
  }
  // Tenant and organization come from the token only, never from the payload.
  const organizationId = organizationScope?.selectedId ?? auth.orgId ?? null
  if (!organizationId) return requestError(400, 'ORGANIZATION_REQUIRED', 'Organization scope required')

  const commandCtx: CommandRuntimeContext = {
    container,
    auth: { ...auth, tenantId: auth.tenantId, orgId: organizationId },
    organizationScope,
    selectedOrganizationId: organizationId,
    organizationIds: [organizationId],
    request: req,
  }
  const services = {
    em: container.resolve('em') as EntityManager,
    commandBus: container.resolve('commandBus') as CommandBus,
    commandCtx,
    scope: { tenantId: auth.tenantId, organizationId, userId: String(auth.sub) },
    hasFeatures: makeHasFeatures(container, String(auth.sub), auth.tenantId, organizationId),
  }

  // Operations are processed in order (FIFO, contract §3).
  const results: PushResult[] = []
  for (const op of parsed.data.operations) {
    results.push(await processOperation(services, op))
  }
  return Response.json({ results })
}

export const openApi: OpenApiRouteDoc = {
  tag: 'MobileSync',
  summary: 'Mobile offline sync: push',
  methods: {
    POST: {
      summary: 'Apply queued client operations (idempotent by opId, version-checked)',
      tags: ['MobileSync'],
      requestBody: { schema: pushRequestSchema },
      responses: [{ status: 200, description: 'Per-operation results', schema: z.object({ results: z.array(z.any()) }) }],
    },
  },
}
