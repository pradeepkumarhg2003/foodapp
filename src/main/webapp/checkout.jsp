<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="com.food.model.Cart,com.food.model.CartItem,java.util.Map" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Checkout</title>
  <link rel="stylesheet" href="style.css" />
  <style>
    :root {
      --bg: #0f172a;
      --panel: #111827;
      --muted: #94a3b8;
      --text: #e5e7eb;
      --primary: #22c55e;
      --primary-600: #16a34a;
      --border: #1f2937;
      --shadow: 0 10px 25px rgba(0,0,0,.35);
      --radius: 14px;
    }

    html, body { height: 100%; }
    body {
      margin: 0;
      background: radial-gradient(1200px 700px at 10% 0%, #0b1223 0%, var(--bg) 55%),
                  radial-gradient(1200px 700px at 100% 10%, #0b1a2f 0%, var(--bg) 60%);
      color: var(--text);
      font-family: ui-sans-serif, -apple-system, Segoe UI, Roboto, Helvetica, Arial, Noto Sans, "Apple Color Emoji", "Segoe UI Emoji";
      display: flex;
      align-items: center;
      justify-content: center;
    }

    .page { width: 100%; max-width: 1100px; padding: 24px; }

    .header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; }
    .title { font-size: 28px; font-weight: 700; letter-spacing: 0.3px; }

    .grid { display: grid; grid-template-columns: 1.2fr .8fr; gap: 18px; }
    @media (max-width: 900px) { .grid { grid-template-columns: 1fr; } }

    .panel { background: linear-gradient(180deg, rgba(255,255,255,.04), rgba(255,255,255,.02)); border: 1px solid var(--border); border-radius: var(--radius); box-shadow: var(--shadow); overflow: hidden; }
    .panel-body { padding: 16px 8px; }
    .section-title { font-weight: 700; margin-bottom: 10px; }
    .section-sub { color: var(--muted); font-size: 14px; margin-bottom: 12px; }

    .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
    .form-grid.full { grid-template-columns: 1fr; }
    .field { display: flex; flex-direction: column; gap: 6px; }
    label { font-size: 13px; color: var(--muted); }
    input, select, textarea {
      padding: 10px 12px;
      border-radius: 10px;
      border: 1px solid var(--border);
      background: #0b1223;
      color: var(--text);
      outline: none;
    }
    textarea { min-height: 88px; resize: vertical; }

    .btn { display: inline-flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 14px; border-radius: 12px; border: 1px solid var(--border); color: var(--text); background: #0b1223; cursor: pointer; text-decoration: none; transition: transform .05s ease, background .2s ease, border-color .2s ease; }
    .btn:hover { background: #0f172a; }
    .btn:active { transform: translateY(1px); }
    .btn.primary { background: linear-gradient(180deg, var(--primary), var(--primary-600)); border-color: rgba(0,0,0,.15); color: #051b0e; font-weight: 800; }
    .btn.ghost { background: #0b1223; }

    .actions { display: flex; gap: 10px; justify-content: flex-end; padding-top: 12px; }

    .summary-line { display: flex; align-items: center; justify-content: space-between; padding: 8px 0; }
    .summary-line.muted { color: var(--muted); font-size: 15px; display: flex}
    .summary-line.total { padding-top: 10px; margin-top: 10px; border-top: 1px dashed var(--border); font-weight: 800; font-size: 18px; }

    .items { display: grid; gap: 10px; padding-top: 6px; }
    .item { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 8px 0; border-bottom: 1px dashed rgba(255,255,255,.06); }
    .item:last-child { border-bottom: none; }
    .item-name { font-weight: 600; }
    .item-meta { color: var(--muted); font-size: 13px; }

    /* Payment UI */
    .payment { display: block; }
    .pay-radio { display: none; }
    .pay-methods { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; margin-bottom: 10px; }
    .method { display: flex; align-items: center; justify-content: center; gap: 8px; padding: 12px; border-radius: 12px; border: 1px solid var(--border); background: #0b1223; cursor: pointer; user-select: none; }
    .method span { font-weight: 700; }
    /* Active state per selected radio */
    #pay-upi:checked ~ .pay-methods label[for="pay-upi"],
    #pay-card:checked ~ .pay-methods label[for="pay-card"],
    #pay-cod:checked ~ .pay-methods label[for="pay-cod"] { border-color: rgba(34,197,94,.45); box-shadow: 0 0 0 2px rgba(34,197,94,.15) inset; }

    .panels { border: 1px dashed var(--border); border-radius: 12px; padding: 12px; }
    .panel-box { display: none; }
    #pay-upi:checked ~ .panels #panel-upi { display: block; }
    #pay-card:checked ~ .panels #panel-card { display: block; }
    #pay-cod:checked ~ .panels #panel-cod { display: block; }

    .providers { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; margin-bottom: 10px; }
    .provider-radio { display: none; }
    .provider { display: flex; align-items: center; justify-content: center; gap: 8px; padding: 10px; border-radius: 10px; border: 1px solid var(--border); background: #0b1223; cursor: pointer; }
    /* Active provider */
    #prov-phonepe:checked ~ .providers label[for="prov-phonepe"],
    #prov-gpay:checked ~ .providers label[for="prov-gpay"],
    #prov-paytm:checked ~ .providers label[for="prov-paytm"] { border-color: rgba(34,197,94,.45); box-shadow: 0 0 0 2px rgba(34,197,94,.15) inset; }

    .tip-grid { display: grid; grid-template-columns: repeat(4, auto); gap: 8px; align-items: center; }
    .tip-radio { display: none; }
    .tip-chip { padding: 8px 12px; border: 1px solid var(--border); border-radius: 999px; cursor: pointer; background: #0b1223; }
    #tip-0:checked ~ .tip-grid label[for="tip-0"],
    #tip-10:checked ~ .tip-grid label[for="tip-10"],
    #tip-15:checked ~ .tip-grid label[for="tip-15"],
    #tip-20:checked ~ .tip-grid label[for="tip-20"] { border-color: rgba(34,197,94,.45); box-shadow: 0 0 0 2px rgba(34,197,94,.15) inset; }
  </style>
</head>
<body>
  <main class="page">
    <div class="header">
      <div class="title">Checkout</div>
      <form action="home">
    	<button type="submit" class="btn">Visit Restaurants</button>
	</form>
    </div>

    <div class="grid">
      <section class="panel">
        <div class="panel-body">
          <div class="section-title">Delivery address</div>
          <div class="form-grid full">
            <div class="field">
              <label for="address1">Address line 1</label>
              <input id="address1" type="text" placeholder="123 Main St" />
            </div>
            <div class="field">
              <label for="address2">Address line 2</label>
              <input id="address2" type="text" placeholder="Apt, suite, etc. (optional)" />
            </div>
          </div>
          <div class="form-grid">
            <div class="field">
              <label for="city">City</label>
              <input id="city" type="text" placeholder="Springfield" />
            </div>
            
          </div>

          <div style="height:12px;"></div>

          <div class="section-title">Payment</div>
          <div class="payment">
            <!-- radios controlling visible panel -->
            <input class="pay-radio" type="radio" name="payment" id="pay-upi" checked>
            <input class="pay-radio" type="radio" name="payment" id="pay-card">
            <input class="pay-radio" type="radio" name="payment" id="pay-cod">

            <div class="pay-methods">
              <label class="method" for="pay-upi">
                <span>UPI</span>
              </label>
              <label class="method" for="pay-card">
                <span>Card</span>
              </label>
              <label class="method" for="pay-cod">
                <span>Cash on Delivery</span>
              </label>
            </div>

            <div class="panels">
              <!-- UPI panel -->
              <div class="panel-box" id="panel-upi">
                <!-- provider selection controls -->
                <input class="provider-radio" type="radio" name="upiProvider" id="prov-phonepe" checked>
                <input class="provider-radio" type="radio" name="upiProvider" id="prov-gpay">
                <input class="provider-radio" type="radio" name="upiProvider" id="prov-paytm">
                <div class="providers">
                  <label class="provider" for="prov-phonepe">📱 PhonePe</label>
                  <label class="provider" for="prov-gpay">🅶 Google Pay</label>
                  <label class="provider" for="prov-paytm">🅿 Paytm</label>
                </div>
                <div class="form-grid full">
                  <div class="field">
                    <label for="upiId">UPI ID</label>
                    <input id="upiId" type="text" placeholder="name@bank or 98xxxxxx@upi" />
                  </div>
                </div>
                <div style="height:8px;"></div>
                <!-- creative: quick tip selection -->
                <input class="tip-radio" type="radio" name="tip" id="tip-0" checked>
                <input class="tip-radio" type="radio" name="tip" id="tip-10">
                <input class="tip-radio" type="radio" name="tip" id="tip-15">
                <input class="tip-radio" type="radio" name="tip" id="tip-20">
                <div class="section-sub">Say thanks to your delivery partner</div>
                <div class="tip-grid">
                  <label class="tip-chip" for="tip-0">No tip</label>
                  <label class="tip-chip" for="tip-10">+10%</label>
                  <label class="tip-chip" for="tip-15">+15%</label>
                  <label class="tip-chip" for="tip-20">+20%</label>
                </div>
              </div>

              <!-- Card panel -->
              <div class="panel-box" id="panel-card">
                <div class="form-grid">
                  <div class="field">
                    <label for="cardName">Name on card</label>
                    <input id="cardName" type="text" placeholder="John Doe" />
                  </div>
                  <div class="field">
                    <label for="cardNumber">Card number</label>
                    <input id="cardNumber" type="text" placeholder="1234 5678 9012 3456" />
                  </div>
                  <div class="field">
                    <label for="exp">Expiry</label>
                    <input id="exp" type="text" placeholder="MM/YY" />
                  </div>
                  <div class="field">
                    <label for="cvv">CVV</label>
                    <input id="cvv" type="password" placeholder="123" />
                  </div>
                </div>
              </div>

              <!-- Cash on Delivery panel -->
              <div class="panel-box" id="panel-cod">
                <div class="section-sub">Pay with cash when your order arrives.</div>
                <div class="form-grid full">
                  <div class="field">
                    <label for="changeFor">Need change for</label>
                    <input id="changeFor" type="text" placeholder="Rs.20 / 50 / 100 (optional)" />
                  </div>
                </div>
              </div>
            </div>
          </div>

          <div class="actions">
            <a class="btn ghost" href="cart.jsp">Back to cart</a>
            <button class="btn primary" type="button">Place order</button>
          </div>
        </div>
      </section>

      <aside class="panel">
        <div class="panel-body">
          <div class="section-title">Order summary</div>
          <div class="items">
            
            <%
          		Cart cart = (Cart) session.getAttribute("cart");
          		Integer restuarantId = (Integer) session.getAttribute("restaurantId");

          		if(cart != null && !cart.getItems().isEmpty()){
            		for(CartItem item :cart.getItems().values()){
       		 %>
            <div class="item">
              <div>
                <div class="item-name"><%=item.getName() %> × <%=item.getQuantity() %></div>
              </div>
              	<div>Rs.<%=item.getPrice() %></div>
              </div>
             </div>
             <%
            	 }
          		}
             %>
          <div style="height:12px;"></div>
          <div class="summary-line muted"><span>Delivery</span><span>Rs. 50  </span></div>
          <div class="summary-line muted"><span>Tax</span><span>Rs. 10  </span></div>
          <div class="summary-line total"><span>Total</span><span><%=cart.getTotalPrice() + 50 + 10 %></span></div>
          <div class="actions">
            <a class="btn ghost" href="menu?restaurantId=<%= session.getAttribute("restaurantId")%>">➕ Add more items</a>
            <a class="btn primary" href="orderConfirmed.jsp">Confirm and pay</a>
          </div>
        </div>
      </aside>
    </div>
  </main>
</body>
</html>


