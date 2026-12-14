import { Button, Group, Input, Modal, SegmentedControl, Select, Stack, Text, TextInput } from "@mantine/core";
import { DatePickerInput } from "@mantine/dates";
import { useState, type FormEvent } from "react";
import { useTranslation } from "react-i18next";

import {
  useAttendanceDeleteMutation,
  useAttendanceSetMutation,
  type AttendanceRow,
  type AttendanceType,
} from "@chantier-frontend/api-core";
import { useNotifications } from "@chantier-frontend/user-interface";

import { FormSubmitAlerts } from "../../../shared/components/FormSubmitAlerts";

const TYPES: AttendanceType[] = ["Absent", "HalfDay", "Late"];

export interface AttendanceFormModalContainerProps {
  rows: AttendanceRow[];
  /** Case touchée ; absent : la personne reste à choisir. */
  tierId: string | null;
  date: string;
  /** Premier et dernier jour saisissables. */
  minDate: string;
  maxDate: string;
  onClose: () => void;
}

/** Signaler qu'une personne n'est pas venue (ou à moitié, ou en retard) à une date, ou la remettre présente. */
export const AttendanceFormModalContainer = ({ rows, tierId, date, minDate, maxDate, onClose }: AttendanceFormModalContainerProps) => {
  const { t } = useTranslation(["team", "common"]);
  const { showNotification } = useNotifications();
  const [person, setPerson] = useState(tierId);
  const [day, setDay] = useState<string | null>(date);
  const markOf = (id: string | null, on: string | null) => rows.find((row) => row.tierId === id)?.marks.find((mark) => mark.date === on);
  const current = markOf(person, day);
  const [type, setType] = useState<AttendanceType>(current?.type ?? "Absent");
  const [note, setNote] = useState(current?.note ?? "");
  const [missing, setMissing] = useState({ person: false, day: false });
  const [submitError, setSubmitError] = useState<unknown>(null);
  const [save, saveState] = useAttendanceSetMutation();
  const [remove, removeState] = useAttendanceDeleteMutation();
  const isBusy = saveState.isLoading || removeState.isLoading;

  // Changer de personne ou de date reprend ce qui y est déjà saisi.
  const select = (id: string | null, on: string | null) => {
    const mark = markOf(id, on);
    setPerson(id);
    setDay(on);
    setType(mark?.type ?? "Absent");
    setNote(mark?.note ?? "");
    setMissing({ person: false, day: false });
  };

  const run = async (action: () => Promise<unknown>, message: string) => {
    setSubmitError(null);
    try {
      await action();
      showNotification({ type: "success", message });
      onClose();
    } catch (error) {
      setSubmitError(error);
    }
  };

  const submit = (event: FormEvent) => {
    event.preventDefault();
    if (isBusy) return;
    setMissing({ person: !person, day: !day });
    if (!person || !day) return;
    const body = { type, note: note.trim() === "" ? null : note.trim() };
    void run(() => save({ tierId: person, date: day, setAttendanceRequest: body }).unwrap(), t("team:attendance.saved"));
  };

  return (
    <Modal opened onClose={onClose} title={t("team:attendance.modalTitle")}>
      <form onSubmit={submit} noValidate>
        <Stack gap="md">
          <FormSubmitAlerts error={submitError} generalTitle={t("team:payroll.generalError")} />
          <Select
            label={t("team:attendance.person")}
            required
            searchable
            data={rows.map((row) => ({ value: row.tierId, label: row.fullName }))}
            value={person}
            onChange={(value) => select(value, day)}
            error={missing.person ? t("team:attendance.personRequired") : undefined}
          />
          <DatePickerInput
            label={t("team:attendance.date")}
            required
            valueFormat="DD/MM/YYYY"
            minDate={minDate}
            maxDate={maxDate}
            value={day}
            onChange={(value) => select(person, value)}
            error={missing.day ? t("team:attendance.dateRequired") : undefined}
          />
          <Input.Wrapper label={t("team:attendance.type.label")}>
            <SegmentedControl
              fullWidth
              size="md"
              data={TYPES.map((value) => ({ value, label: t(`team:attendance.type.${value}`) }))}
              value={type}
              onChange={(value) => setType(value as AttendanceType)}
            />
          </Input.Wrapper>
          <TextInput label={t("team:attendance.note")} maxLength={200} value={note} onChange={(event) => setNote(event.currentTarget.value)} />
          {current?.recordedByName ? (
            <Text size="sm" c="dimmed">
              {t("team:attendance.recorded", { name: current.recordedByName })}
            </Text>
          ) : null}
          <Group justify="space-between">
            {current && person && day ? (
              <Button
                variant="outline"
                color="red"
                loading={removeState.isLoading}
                disabled={saveState.isLoading}
                onClick={() => void run(() => remove({ tierId: person, date: day }).unwrap(), t("team:attendance.removed"))}
              >
                {t("team:attendance.markPresent")}
              </Button>
            ) : (
              <span />
            )}
            <Group>
              <Button variant="default" onClick={onClose} disabled={isBusy}>
                {t("common:actions.cancel")}
              </Button>
              <Button type="submit" loading={saveState.isLoading} disabled={removeState.isLoading}>
                {t("common:actions.save")}
              </Button>
            </Group>
          </Group>
        </Stack>
      </form>
    </Modal>
  );
};
