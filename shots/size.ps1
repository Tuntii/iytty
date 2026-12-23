# What the exe's bytes are: the linker's map of the new and the old one.
$j = @(); foreach ($v in @(@('new','.'),@('old','base'))) { $j += Start-Process iyi -ArgumentList "build --release iytty.iyi -o m_$($v[0]).exe --link-flags /MAP:$PWD\$($v[0]).map" -PassThru -NoNewWindow -WorkingDirectory $v[1] }
$j | ForEach-Object { $h = $_.Handle; $_.WaitForExit(); "note exit $($_.ExitCode)" }
python .\shots\size.py
