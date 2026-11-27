import { Button, Code, CopyButton, Group, Modal, Stack, Text } from "@mantine/core";
import { useTranslation } from "react-i18next";

import type { UserCredentialsResponse } from "@chantier-frontend/api-core";
import { Ltr } from "@chantier-frontend/i18n";

/**
 * Mot de passe provisoire, montré une seule fois (CA-004.1). La fenêtre ne se ferme que par son bouton :
 * un clic à côté ne doit pas faire perdre le mot de passe.
 */
export const CredentialsModal = ({ credentials, onClose }: { credentials: UserCredentialsResponse; onClose: () => void }) => {
  const { t } = useTranslation("team");
  const { user, temporaryPassword } = credentials;

  return (
    <Modal opened onClose={onClose} title={t("users.credentialsTitle")} withCloseButton={false} closeOnClickOutside={false} closeOnEscape={false}>
      <Stack gap="md">
        <Text>{t("users.credentialsMessage", { name: user.fullName, userName: user.userName })}</Text>
        <Group justify="center">
          <Code fz="xl" p="sm">
            <Ltr>{temporaryPassword}</Ltr>
          </Code>
        </Group>
        <Group justify="space-between">
          <CopyButton value={temporaryPassword}>
            {({ copied, copy }) => (
              <Button variant="default" onClick={copy}>
                {copied ? t("users.copied") : t("users.copy")}
              </Button>
            )}
          </CopyButton>
          <Button onClick={onClose}>{t("users.done")}</Button>
        </Group>
      </Stack>
    </Modal>
  );
};
