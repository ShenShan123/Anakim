* Clock feedthrough onto a held bias node with complementary switches.
.subckt clock_hold vclk1 vclk2 vb1 vout1 vdd vss
${prefix}1 midpoint vclk1 vb1 vss ${nmos} ${width}
${prefix}2 midpoint vclk2 vb1 vdd ${pmos} ${mir}
${prefix}3 vout1 vclk1 midpoint vss ${nmos} ${width}
${prefix}4 vout1 vclk2 midpoint vdd ${pmos} ${mir}
Cmid midpoint vss 100f
Chold vout1 vss 1p
.ends clock_hold
