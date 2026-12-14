{
  runCommand,
  generated,
  designSystem,
}:

runCommand "design-system-generated-check" { } ''
  for directory in ${toString (builtins.attrNames (builtins.readDir generated))}; do
    diff -r ${generated}/$directory ${designSystem}/$directory \
      || { echo "generated/$directory differs from the build. Run pnpm generate."; exit 1; }
  done
  touch $out
''
