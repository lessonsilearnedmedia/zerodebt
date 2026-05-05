<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<h1><div class="heading">
    Your money your future. Be hero by getting at Zero.
</div>


</h1> 
<title>Debt Calculator</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>
  body {
    font-family: 'Segoe UI', sans-serif;
    background: #f4f6fb;
    margin: 0;
    padding: 40px;
  }

  .container {
    max-width: 1000px;
    margin: auto;
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
  }

  .card {
    background: white;
    padding: 25px;
    border-radius: 16px;
    box-shadow: 0 10px 30px rgba(0,0,0,0.08);
  }

  h1 {
    margin-bottom: 20px;
  }

  .heading{
    max-width: 1000px;
    margin: auto;
    display: grid;
    grid-template-columns: 1,5fr 1,5fr;
    gap: 20px;
  }

  input {
    width: 100%;
    padding: 12px;
    margin-bottom: 12px;
    border-radius: 8px;
    border: 1px solid #ddd;
  }

  button {
    width: 100%;
    padding: 14px;
    background: black;
    color: white;
    border: none;
    border-radius: 10px;
    cursor: pointer;
  }

  .result {
    margin-top: 20px;
    line-height: 1.6;
  }

  canvas {
    max-height: 300px;
  }

  @media (max-width: 768px) {
    .container {
      grid-template-columns: 1fr;
    }
  }
</style>
</head>

<body>

<div class="container">

  <!-- INPUT CARD -->
  <div class="card">
    <h1>Debt Calculator</h1>

    <input id="debt" type="number" placeholder="Total Debt ($)">
    <input id="rate" type="number" placeholder="Interest Rate (%)">
    <input id="payment" type="number" placeholder="Monthly Payment ($)">

    <button onclick="calculate()">Calculate</button>

    <div class="result" id="result"></div>
  </div>

  <!-- CHART CARD -->
  <div class="card">
    <h2>Balance Over Time</h2>
    <canvas id="chart"></canvas>
  </div>

</div>

<script>
let chart;

function calculate() {
  let D = parseFloat(document.getElementById("debt").value);
  let annualRate = parseFloat(document.getElementById("rate").value);
  let P = parseFloat(document.getElementById("payment").value);

  let r = annualRate / 100 / 12;

  if (!D || !annualRate || !P) {
    alert("Please fill all fields");
    return;
  }

  if (P <= D * r) {
    document.getElementById("result").innerHTML =
      "⚠️ Payment too low. Debt will never be paid off.";
    return;
  }

  let balance = D;
  let months = 0;
  let labels = [];
  let balances = [];

  while (balance > 0 && months < 600) {
    let interest = balance * r;
    balance = balance + interest - P;
    months++;

    labels.push("M" + months);
    balances.push(Math.max(balance, 0));
  }

  let totalPaid = months * P;
  let interestPaid = totalPaid - D;

  document.getElementById("result").innerHTML = `
    <strong>Months:</strong> ${months}<br>
    <strong>Years:</strong> ${(months / 12).toFixed(1)}<br>
    <strong>Total Paid:</strong> $${totalPaid.toFixed(2)}<br>
    <strong>Interest:</strong> $${interestPaid.toFixed(2)}
  `;

  // Destroy old chart if exists
  if (chart) {
    chart.destroy();
  }

  // Create chart
  const ctx = document.getElementById('chart').getContext('2d');

  chart = new Chart(ctx, {
    type: 'line',
    data: {
      labels: labels,
      datasets: [{
        label: 'Remaining Balance',
        data: balances,
        borderWidth: 3,
        tension: 0.2
      }]
    },
    options: {
      responsive: true,
      plugins: {
        legend: { display: true }
      }
    }
  });
}
</script>

</body>
</html>
