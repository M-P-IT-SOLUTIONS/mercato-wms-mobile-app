type RbacLike = {
  userHasAllFeatures?: (
    userId: string,
    required: string[],
    scope: { tenantId: string | null; organizationId: string | null },
  ) => Promise<boolean>
}

/**
 * Feature check for the sync core. The routes only require authentication; what a user may
 * pull or push is decided per entity type (adapter.readFeatures / writeFeatures) and, for
 * writes, again by the OM command itself. Fails closed.
 */
export function makeHasFeatures(
  container: { resolve: <T = unknown>(name: string) => T },
  userId: string,
  tenantId: string,
  organizationId: string,
): (features: string[]) => Promise<boolean> {
  return async (features) => {
    try {
      const rbac = container.resolve<RbacLike | undefined>('rbacService')
      if (typeof rbac?.userHasAllFeatures !== 'function') return false
      return await rbac.userHasAllFeatures(userId, features, { tenantId, organizationId })
    } catch {
      return false
    }
  }
}
