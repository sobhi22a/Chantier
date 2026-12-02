import { ActionIcon, Alert, Badge, Button, FileInput, Group, Image, Loader, Modal, SimpleGrid, Stack, Text, Title, UnstyledButton } from "@mantine/core";
import { IconAlertTriangle, IconPhotoPlus, IconTrash } from "@tabler/icons-react";
import { useState } from "react";
import { useTranslation } from "react-i18next";

import { useCashPhotoContentQuery, type CashExpensePhotoItem } from "@chantier-frontend/api-core";
import { Ltr } from "@chantier-frontend/i18n";

/**
 * Justificatif lu avec la session (cookie) : jamais d'URL publique (ADR 0025). Le JPEG se charge à la demande ; un clic l'agrandit.
 * Une photo dont le fichier n'est pas encore arrivé (`Pending`) est signalée, pas affichée (CA-CAI-004.2).
 */
const PhotoThumb = ({ photo, index, onRemove }: { photo: CashExpensePhotoItem; index: number; onRemove?: () => void }) => {
  const { t } = useTranslation("cash");
  const [opened, setOpened] = useState(false);
  const pending = photo.contentStatus !== "Uploaded";
  const { data: url, isLoading, isError } = useCashPhotoContentQuery({ photoId: photo.id }, { skip: pending });

  const remove = onRemove ? (
    <ActionIcon variant="light" color="red" size="lg" aria-label={t("photos.remove", { index })} onClick={onRemove}>
      <IconTrash size={18} aria-hidden />
    </ActionIcon>
  ) : null;

  if (pending) {
    return (
      <Group gap="xs">
        <Badge color="orange" variant="light" size="lg" tt="none" leftSection={<IconAlertTriangle size={14} aria-hidden />}>
          {t("photos.pending")}
        </Badge>
        {remove}
      </Group>
    );
  }
  if (isLoading) return <Loader size="sm" aria-label={t("photos.loading")} />;
  if (isError || !url) {
    return (
      <Text size="sm" c="dimmed">
        {t("photos.unavailable")}
      </Text>
    );
  }

  return (
    <Stack gap={4} align="flex-start">
      <UnstyledButton onClick={() => setOpened(true)} aria-label={t("photos.open", { index })} mih={24}>
        <Image src={url} alt={t("photos.alt", { index })} h={110} w="auto" fit="cover" radius="sm" loading="lazy" />
      </UnstyledButton>
      {remove}
      <Modal opened={opened} onClose={() => setOpened(false)} size="xl" title={t("photos.alt", { index })} closeButtonProps={{ "aria-label": t("photos.close") }}>
        <Image src={url} alt={t("photos.alt", { index })} fit="contain" mah="75vh" />
      </Modal>
    </Stack>
  );
};

export interface CashPhotosProps {
  photos: readonly CashExpensePhotoItem[];
  /** Photos annoncées dont le fichier n'est pas arrivé comprises : elles occupent aussi une place. */
  used: number;
  max: number;
  /** Titulaire, dépense à laquelle une photo peut encore s'ajouter. */
  canAdd: boolean;
  /** Titulaire, dépense encore modifiable : sinon une photo ne se retire plus. */
  canRemove: boolean;
  uploading: boolean;
  /** Message traduit de la dernière erreur d'envoi. */
  error: string | null;
  onAdd: (file: File) => void;
  /** Un échec reprenable (réseau, serveur) : « Réessayer l'envoi » reprend la même photo, sans en créer une autre. */
  canRetry?: boolean;
  onRetry?: () => void;
  onRemove: (photo: CashExpensePhotoItem) => void;
}

/** Justificatifs d'une dépense : vignettes authentifiées, 5 au plus, ajout d'un JPEG réduit avant l'envoi, retrait (CA-CAI-004). */
export const CashPhotos = ({ photos, used, max, canAdd, canRemove, uploading, error, onAdd, canRetry = false, onRetry, onRemove }: CashPhotosProps) => {
  const { t } = useTranslation("cash");
  const atLimit = used >= max;

  return (
    <Stack gap="sm" role="group" aria-label={t("photos.title")}>
      <Group justify="space-between" align="center">
        <Title order={3} size="h4">
          {t("photos.title")}
        </Title>
        <Text size="sm" c="dimmed">
          <Ltr>{t("photos.count", { count: used, max })}</Ltr>
        </Text>
      </Group>

      {photos.length > 0 ? (
        <SimpleGrid cols={{ base: 2, sm: 3 }} spacing="sm">
          {photos.map((photo, position) => (
            <PhotoThumb key={photo.id} photo={photo} index={position + 1} onRemove={canRemove ? () => onRemove(photo) : undefined} />
          ))}
        </SimpleGrid>
      ) : (
        <Text c="dimmed">{t("photos.none")}</Text>
      )}

      {error ? (
        <Alert color="red" variant="light" icon={<IconAlertTriangle aria-hidden />} role="alert">
          <Stack gap="xs" align="flex-start">
            {error}
            {canRetry && onRetry ? (
              <Button variant="default" size="compact-md" onClick={onRetry} disabled={uploading}>
                {t("photos.retry")}
              </Button>
            ) : null}
          </Stack>
        </Alert>
      ) : null}

      {canAdd ? (
        atLimit ? (
          <Text size="sm" c="orange.9">
            {t("photos.limit", { count: max })}
          </Text>
        ) : (
          <FileInput
            label={t("photos.add")}
            description={t("photos.addHelp")}
            accept="image/jpeg"
            leftSection={<IconPhotoPlus size={16} aria-hidden />}
            value={null}
            disabled={uploading}
            onChange={(file) => {
              if (file) onAdd(file);
            }}
          />
        )
      ) : null}
      {uploading ? (
        <Group gap="xs" role="status">
          <Loader size="xs" />
          <Text size="sm">{t("photos.sending")}</Text>
        </Group>
      ) : null}
    </Stack>
  );
};
