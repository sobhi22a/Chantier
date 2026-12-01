using System.Globalization;
using System.IO.Compression;
using System.Text;
using System.Xml;

namespace Chantier.Core.Exports;

/// <summary>Texte en gras (titres de colonnes et libelle du total).</summary>
public sealed record XlsxTitle(string Text);

/// <summary>Montant en DZD (2 decimales).</summary>
public sealed record XlsxAmount(decimal Value, bool Bold = false);

/// <summary>Quantite (3 decimales au plus).</summary>
public sealed record XlsxQuantity(decimal Value);

/// <summary>Feuille : largeurs des colonnes et lignes ; la premiere ligne reste visible au defilement.</summary>
public sealed record XlsxSheet(string Name, IReadOnlyList<int> Widths, IReadOnlyList<IReadOnlyList<object?>> Rows);

/// <summary>
/// Classeur Excel (.xlsx) minimal, ecrit avec la seule bibliotheque de base. Les textes sont des chaines en ligne : un nom qui
/// commence par « = » n'est jamais lu comme une formule.
/// </summary>
public static class XlsxWorkbook
{
    public const string ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

    private const string Main = "http://schemas.openxmlformats.org/spreadsheetml/2006/main";
    private const string Relations = "http://schemas.openxmlformats.org/officeDocument/2006/relationships";
    private const string PackageRelations = "http://schemas.openxmlformats.org/package/2006/relationships";
    private const string Declaration = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>";

    // Index des styles de styles.xml.
    private const int Plain = 0;
    private const int Bold = 1;
    private const int Amount = 2;
    private const int Date = 3;
    private const int Measure = 4;
    private const int BoldAmount = 5;

    private static readonly DateOnly ExcelEpoch = new(1899, 12, 30);

    private const string Styles = Declaration
        + "<styleSheet xmlns=\"" + Main + "\">"
        + "<numFmts count=\"2\"><numFmt numFmtId=\"164\" formatCode=\"dd/mm/yyyy\"/><numFmt numFmtId=\"165\" formatCode=\"#,##0.###\"/></numFmts>"
        + "<fonts count=\"2\"><font><sz val=\"11\"/><name val=\"Calibri\"/></font><font><b/><sz val=\"11\"/><name val=\"Calibri\"/></font></fonts>"
        + "<fills count=\"2\"><fill><patternFill patternType=\"none\"/></fill><fill><patternFill patternType=\"gray125\"/></fill></fills>"
        + "<borders count=\"1\"><border/></borders>"
        + "<cellStyleXfs count=\"1\"><xf/></cellStyleXfs>"
        + "<cellXfs count=\"6\">"
        + "<xf xfId=\"0\"/>"
        + "<xf xfId=\"0\" fontId=\"1\" applyFont=\"1\"/>"
        + "<xf xfId=\"0\" numFmtId=\"4\" applyNumberFormat=\"1\"/>"
        + "<xf xfId=\"0\" numFmtId=\"164\" applyNumberFormat=\"1\"/>"
        + "<xf xfId=\"0\" numFmtId=\"165\" applyNumberFormat=\"1\"/>"
        + "<xf xfId=\"0\" numFmtId=\"4\" fontId=\"1\" applyNumberFormat=\"1\" applyFont=\"1\"/>"
        + "</cellXfs>"
        + "<cellStyles count=\"1\"><cellStyle name=\"Normal\" xfId=\"0\" builtinId=\"0\"/></cellStyles>"
        + "</styleSheet>";

    public static byte[] Write(IReadOnlyList<XlsxSheet> sheets)
    {
        using var buffer = new MemoryStream();
        using (var archive = new ZipArchive(buffer, ZipArchiveMode.Create, leaveOpen: true))
        {
            Add(archive, "[Content_Types].xml", ContentTypes(sheets.Count));
            Add(archive, "_rels/.rels", Declaration + $"<Relationships xmlns=\"{PackageRelations}\">"
                + $"<Relationship Id=\"rId1\" Type=\"{Relations}/officeDocument\" Target=\"xl/workbook.xml\"/></Relationships>");
            Add(archive, "xl/workbook.xml", Workbook(sheets));
            Add(archive, "xl/_rels/workbook.xml.rels", WorkbookRelations(sheets.Count));
            Add(archive, "xl/styles.xml", Styles);
            for (var index = 0; index < sheets.Count; index++)
            {
                Add(archive, $"xl/worksheets/sheet{index + 1}.xml", Sheet(sheets[index]));
            }
        }

        return buffer.ToArray();
    }

    private static void Add(ZipArchive archive, string path, string content)
    {
        using var stream = archive.CreateEntry(path, CompressionLevel.Optimal).Open();
        var bytes = new UTF8Encoding(encoderShouldEmitUTF8Identifier: false).GetBytes(content);
        stream.Write(bytes, 0, bytes.Length);
    }

    private static string ContentTypes(int count)
    {
        const string prefix = "application/vnd.openxmlformats-officedocument.spreadsheetml.";
        var sheets = string.Concat(Enumerable.Range(1, count).Select(number =>
            $"<Override PartName=\"/xl/worksheets/sheet{number}.xml\" ContentType=\"{prefix}worksheet+xml\"/>"));
        return Declaration + "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
            + "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
            + "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
            + $"<Override PartName=\"/xl/workbook.xml\" ContentType=\"{prefix}sheet.main+xml\"/>"
            + $"<Override PartName=\"/xl/styles.xml\" ContentType=\"{prefix}styles+xml\"/>"
            + sheets + "</Types>";
    }

    private static string Workbook(IReadOnlyList<XlsxSheet> sheets)
    {
        var list = string.Concat(sheets.Select((sheet, index) =>
            $"<sheet name=\"{System.Security.SecurityElement.Escape(sheet.Name)}\" sheetId=\"{index + 1}\" r:id=\"rId{index + 1}\"/>"));
        return Declaration + $"<workbook xmlns=\"{Main}\" xmlns:r=\"{Relations}\"><sheets>{list}</sheets></workbook>";
    }

    private static string WorkbookRelations(int count)
    {
        var sheets = string.Concat(Enumerable.Range(1, count).Select(number =>
            $"<Relationship Id=\"rId{number}\" Type=\"{Relations}/worksheet\" Target=\"worksheets/sheet{number}.xml\"/>"));
        return Declaration + $"<Relationships xmlns=\"{PackageRelations}\">{sheets}"
            + $"<Relationship Id=\"rId{count + 1}\" Type=\"{Relations}/styles\" Target=\"styles.xml\"/></Relationships>";
    }

    private static string Sheet(XlsxSheet sheet)
    {
        var text = new StringBuilder();
        using (var writer = XmlWriter.Create(text, new XmlWriterSettings { OmitXmlDeclaration = true }))
        {
            writer.WriteStartElement("worksheet", Main);

            writer.WriteStartElement("sheetViews", Main);
            writer.WriteStartElement("sheetView", Main);
            writer.WriteAttributeString("workbookViewId", "0");
            writer.WriteStartElement("pane", Main);
            writer.WriteAttributeString("ySplit", "1");
            writer.WriteAttributeString("topLeftCell", "A2");
            writer.WriteAttributeString("activePane", "bottomLeft");
            writer.WriteAttributeString("state", "frozen");
            writer.WriteEndElement();
            writer.WriteEndElement();
            writer.WriteEndElement();

            writer.WriteStartElement("cols", Main);
            for (var column = 0; column < sheet.Widths.Count; column++)
            {
                writer.WriteStartElement("col", Main);
                writer.WriteAttributeString("min", Number(column + 1));
                writer.WriteAttributeString("max", Number(column + 1));
                writer.WriteAttributeString("width", Number(sheet.Widths[column]));
                writer.WriteAttributeString("customWidth", "1");
                writer.WriteEndElement();
            }

            writer.WriteEndElement();

            writer.WriteStartElement("sheetData", Main);
            for (var row = 0; row < sheet.Rows.Count; row++)
            {
                writer.WriteStartElement("row", Main);
                writer.WriteAttributeString("r", Number(row + 1));
                for (var column = 0; column < sheet.Rows[row].Count; column++)
                {
                    Cell(writer, $"{ColumnName(column)}{Number(row + 1)}", sheet.Rows[row][column]);
                }

                writer.WriteEndElement();
            }

            writer.WriteEndElement();
            writer.WriteEndElement();
        }

        return Declaration + text;
    }

    private static void Cell(XmlWriter writer, string reference, object? value)
    {
        switch (value)
        {
            case null:
                return;
            case string text:
                Text(writer, reference, text, Plain);
                return;
            case XlsxTitle title:
                Text(writer, reference, title.Text, Bold);
                return;
            case XlsxAmount amount:
                Value(writer, reference, amount.Value.ToString(CultureInfo.InvariantCulture), amount.Bold ? BoldAmount : Amount);
                return;
            case XlsxQuantity quantity:
                Value(writer, reference, quantity.Value.ToString(CultureInfo.InvariantCulture), Measure);
                return;
            case DateOnly date:
                Value(writer, reference, Number(date.DayNumber - ExcelEpoch.DayNumber), Date);
                return;
            case int number:
                Value(writer, reference, Number(number), Plain);
                return;
            case decimal number:
                Value(writer, reference, number.ToString(CultureInfo.InvariantCulture), Plain);
                return;
            default:
                throw new ArgumentException($"Type de cellule inconnu : {value.GetType().Name}.", nameof(value));
        }
    }

    private static void Value(XmlWriter writer, string reference, string value, int style)
    {
        writer.WriteStartElement("c", Main);
        writer.WriteAttributeString("r", reference);
        writer.WriteAttributeString("s", Number(style));
        writer.WriteElementString("v", Main, value);
        writer.WriteEndElement();
    }

    private static void Text(XmlWriter writer, string reference, string value, int style)
    {
        writer.WriteStartElement("c", Main);
        writer.WriteAttributeString("r", reference);
        writer.WriteAttributeString("s", Number(style));
        writer.WriteAttributeString("t", "inlineStr");
        writer.WriteStartElement("is", Main);
        writer.WriteStartElement("t", Main);
        writer.WriteAttributeString("xml", "space", null, "preserve");
        writer.WriteString(Printable(value));
        writer.WriteEndElement();
        writer.WriteEndElement();
        writer.WriteEndElement();
    }

    /// <summary>Retire les caracteres interdits en XML (un texte colle peut en contenir).</summary>
    private static string Printable(string value)
    {
        var text = new StringBuilder(value.Length);
        for (var index = 0; index < value.Length; index++)
        {
            if (XmlConvert.IsXmlChar(value[index]))
            {
                text.Append(value[index]);
            }
            else if (index + 1 < value.Length && XmlConvert.IsXmlSurrogatePair(value[index + 1], value[index]))
            {
                text.Append(value[index]).Append(value[++index]);
            }
        }

        return text.ToString();
    }

    private static string Number(int value) => value.ToString(CultureInfo.InvariantCulture);

    private static string ColumnName(int index)
    {
        var name = string.Empty;
        for (var rest = index + 1; rest > 0; rest = (rest - 1) / 26)
        {
            name = (char)('A' + ((rest - 1) % 26)) + name;
        }

        return name;
    }
}
