import { licenseCacheHours, licenseMaxActivations, supabaseAdmin } from "./env.ts";

function nowIso() {
  return new Date().toISOString();
}

export async function countActiveActivations(licenseId: number) {
  const { count, error } = await supabaseAdmin
    .from("activations")
    .select("*", { count: "exact", head: true })
    .eq("license_id", licenseId)
    .is("deactivated_at", null);
  if (error) {
    throw new Error(error.message);
  }
  return count ?? 0;
}

export async function buildAccessPayload(licenseRow: Record<string, unknown>, activationId: string | null) {
  const activeActivations = await countActiveActivations(Number(licenseRow.id));
  return {
    status: licenseRow.status,
    license_key: licenseRow.license_key,
    customer_email: licenseRow.customer_email,
    activation_id: activationId,
    max_activations: Number(licenseRow.max_activations),
    active_activations: activeActivations,
    issued_at: nowIso(),
    cache_expires_at: new Date(Date.now() + licenseCacheHours * 3600 * 1000).toISOString(),
  };
}

export async function getLicenseByKey(licenseKey: string) {
  const { data, error } = await supabaseAdmin
    .from("licenses")
    .select("*")
    .eq("license_key", licenseKey.trim())
    .eq("status", "active")
    .maybeSingle();
  if (error) {
    throw new Error(error.message);
  }
  return data;
}

export async function getLicenseByInstallation(installationId: string) {
  const { data: activation, error: activationError } = await supabaseAdmin
    .from("activations")
    .select("*")
    .eq("installation_id", installationId.trim())
    .is("deactivated_at", null)
    .order("last_seen_at", { ascending: false })
    .limit(1)
    .maybeSingle();
  if (activationError) {
    throw new Error(activationError.message);
  }
  if (!activation) {
    return null;
  }
  const { data: licenseRow, error: licenseError } = await supabaseAdmin
    .from("licenses")
    .select("*")
    .eq("id", activation.license_id)
    .eq("status", "active")
    .maybeSingle();
  if (licenseError) {
    throw new Error(licenseError.message);
  }
  if (!licenseRow) {
    return null;
  }
  return { licenseRow, activation };
}

export async function activateLicenseForInstallation(
  licenseRow: Record<string, unknown>,
  installationId: string,
  deviceName: string,
  hardwareId: string,
) {
  const { data: existing, error: existingError } = await supabaseAdmin
    .from("activations")
    .select("*")
    .eq("license_id", Number(licenseRow.id))
    .eq("installation_id", installationId)
    .is("deactivated_at", null)
    .maybeSingle();
  if (existingError) {
    throw new Error(existingError.message);
  }

  if (existing) {
    const { error: updateError } = await supabaseAdmin
      .from("activations")
      .update({
        device_name: deviceName,
        hardware_id: hardwareId,
        last_seen_at: nowIso(),
      })
      .eq("id", existing.id);
    if (updateError) {
      throw new Error(updateError.message);
    }
    return buildAccessPayload(licenseRow, existing.id);
  }

  if (hardwareId) {
    const { data: existingDeviceActivation, error: deviceLookupError } = await supabaseAdmin
      .from("activations")
      .select("*")
      .eq("license_id", Number(licenseRow.id))
      .eq("hardware_id", hardwareId)
      .is("deactivated_at", null)
      .maybeSingle();
    if (deviceLookupError) {
      throw new Error(deviceLookupError.message);
    }

    if (existingDeviceActivation) {
      const { error: updateError } = await supabaseAdmin
        .from("activations")
        .update({
          installation_id: installationId,
          device_name: deviceName,
          hardware_id: hardwareId,
          last_seen_at: nowIso(),
        })
        .eq("id", existingDeviceActivation.id);
      if (updateError) {
        throw new Error(updateError.message);
      }
      return buildAccessPayload(licenseRow, existingDeviceActivation.id);
    }
  }

  const activeCount = await countActiveActivations(Number(licenseRow.id));
  if (activeCount >= Number(licenseRow.max_activations ?? licenseMaxActivations)) {
    throw new Error("This license is already active on the maximum number of Macs.");
  }

  const activationId = crypto.randomUUID();
  const { error: insertError } = await supabaseAdmin.from("activations").insert({
    id: activationId,
    license_id: Number(licenseRow.id),
    installation_id: installationId,
    device_name: deviceName,
    hardware_id: hardwareId,
    created_at: nowIso(),
    last_seen_at: nowIso(),
    deactivated_at: null,
  });
  if (insertError) {
    throw new Error(insertError.message);
  }
  return buildAccessPayload(licenseRow, activationId);
}
