Benchmark

Benchmark run from 2026-12-29 06:33:41.194618Z UTC

## System

Benchmark suite executing on the following system:

<table style="width: 1%">
  <tr>
    <th style="width: 1%; white-space: nowrap">Operating System</th>
    <td>macOS</td>
  </tr><tr>
    <th style="white-space: nowrap">CPU Information</th>
    <td style="white-space: nowrap">Apple M5 Pro</td>
  </tr><tr>
    <th style="white-space: nowrap">Number of Available Cores</th>
    <td style="white-space: nowrap">4</td>
  </tr><tr>
    <th style="white-space: nowrap">Available Memory</th>
    <td style="white-space: nowrap">48 GB</td>
  </tr><tr>
    <th style="white-space: nowrap">Elixir Version</th>
    <td style="white-space: nowrap">1.20.4</td>
  </tr><tr>
    <th style="white-space: nowrap">Erlang Version</th>
    <td style="white-space: nowrap">29.0.4</td>
  </tr>
</table>

## Configuration

Benchmark suite executing with the following configuration:

<table style="width: 1%">
  <tr>
    <th style="width: 1%">:time</th>
    <td style="white-space: nowrap">5 s</td>
  </tr><tr>
    <th>:parallel</th>
    <td style="white-space: nowrap">1</td>
  </tr><tr>
    <th>:warmup</th>
    <td style="white-space: nowrap">2 s</td>
  </tr>
</table>

## Statistics



Run Time

<table style="width: 1%">
  <tr>
    <th>Name</th>
    <th style="text-align: right">IPS</th>
    <th style="text-align: right">Average</th>
    <th style="text-align: right">Deviation</th>
    <th style="text-align: right">Median</th>
    <th style="text-align: right">99th&nbsp;%</th>
  </tr>

  <tr>
    <td style="white-space: nowrap">ASCII to 63</td>
    <td style="white-space: nowrap; text-align: right">266.05 K</td>
    <td style="white-space: nowrap; text-align: right">3.76 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;755.71%</td>
    <td style="white-space: nowrap; text-align: right">2.50 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">14.79 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">Emoji to 63</td>
    <td style="white-space: nowrap; text-align: right">166.80 K</td>
    <td style="white-space: nowrap; text-align: right">6.00 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;170.77%</td>
    <td style="white-space: nowrap; text-align: right">4.88 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">28.90 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">Regional indicator to 63</td>
    <td style="white-space: nowrap; text-align: right">162.84 K</td>
    <td style="white-space: nowrap; text-align: right">6.14 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;110.54%</td>
    <td style="white-space: nowrap; text-align: right">5.29 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">20.97 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">ASCII to 999</td>
    <td style="white-space: nowrap; text-align: right">151.89 K</td>
    <td style="white-space: nowrap; text-align: right">6.58 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;115.21%</td>
    <td style="white-space: nowrap; text-align: right">5.71 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">24.21 &micro;s</td>
  </tr>

</table>


Run Time Comparison

<table style="width: 1%">
  <tr>
    <th>Name</th>
    <th style="text-align: right">IPS</th>
    <th style="text-align: right">Slower</th>
  <tr>
    <td style="white-space: nowrap">ASCII to 63</td>
    <td style="white-space: nowrap;text-align: right">266.05 K</td>
    <td>&nbsp;</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">Emoji to 63</td>
    <td style="white-space: nowrap; text-align: right">166.80 K</td>
    <td style="white-space: nowrap; text-align: right">1.59x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">Regional indicator to 63</td>
    <td style="white-space: nowrap; text-align: right">162.84 K</td>
    <td style="white-space: nowrap; text-align: right">1.63x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">ASCII to 999</td>
    <td style="white-space: nowrap; text-align: right">151.89 K</td>
    <td style="white-space: nowrap; text-align: right">1.75x</td>
  </tr>

</table>



Memory Usage

<table style="width: 1%">
  <tr>
    <th>Name</th>
    <th style="text-align: right">Average</th>
    <th style="text-align: right">Factor</th>
  </tr>
  <tr>
    <td style="white-space: nowrap">ASCII to 63</td>
    <td style="white-space: nowrap">4.41 KB</td>
    <td>&nbsp;</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">Emoji to 63</td>
    <td style="white-space: nowrap">22.34 KB</td>
    <td>5.07x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">Regional indicator to 63</td>
    <td style="white-space: nowrap">30.13 KB</td>
    <td>6.84x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">ASCII to 999</td>
    <td style="white-space: nowrap">4.35 KB</td>
    <td>0.99x</td>
  </tr>
</table>