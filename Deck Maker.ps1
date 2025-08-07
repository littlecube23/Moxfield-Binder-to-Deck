Add-Type -AssemblyName System.Windows.Forms

# Create and configure the OpenFileDialog
$openFileDialog = New-Object System.Windows.Forms.OpenFileDialog
$openFileDialog.Filter = "CSV Files (*.csv)|*.csv"
$openFileDialog.Title = "Select a CSV file"
$openFileDialog.Multiselect = $false

# Show the dialog and check if the user selected a file
if ($openFileDialog.ShowDialog() -eq "OK") {
    $CsvFilePath = $openFileDialog.FileName
}
else {
    Write-Error "No file was selected."
    exit
}

try {
    # Import the CSV file
    $csvData = Import-Csv -Path $CsvFilePath -ErrorAction Stop

    # Process each row and format the output
    $outputLines = foreach ($row in $csvData) {
        $count = $row.Count.Trim()
        $name = $row.Name.Trim()
        $edition = $row.Edition.Trim().ToUpper()
        $collectorNumber = $row.'Collector Number'.Trim()

        # Format the line as requested
        "$count $name ($edition) $collectorNumber"
    }

    # Output the formatted lines
    $outputLines | ForEach-Object { Write-Output $_ }

    # Keep the console open until the user types 'exit' or closes the window
    Write-Host "`nType 'exit' to close the script."
    do {
        $input = Read-Host
    } while ($input -ne "exit")
}
catch {
    if ($_.Exception.Message -like "*Could not find a part of the path*") {
        Write-Error "Error: The file '$CsvFilePath' was not found."
    }
    else {
        Write-Error "An error occurred: $($_.Exception.Message)"
    }

    # Keep the console open even on error
    Write-Host "`nType 'exit' to close the script."
    do {
        $input = Read-Host
    } while ($input -ne "exit")
}
finally {
    # Clean up the dialog object
    $openFileDialog.Dispose()
}