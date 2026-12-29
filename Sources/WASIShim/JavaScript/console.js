const decoder = new TextDecoder("utf-8", { ignoreBOM: true });

export const logLine = (line) => console.log(decoder.decode(line));
export const errorLine = (line) => console.error(decoder.decode(line));
