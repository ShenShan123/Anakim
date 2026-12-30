* Three cascaded switches with two local storage nodes.
.subckt isolated_hold_bank vclk1 vclk2 vdd vin1 vout1 vss
${prefix}n1 a vclk1 vin1 vss ${nmos} ${width} M=2
${prefix}p1 a vclk2 vin1 vdd ${pmos} ${mir} M=2
${prefix}n2 b vclk1 a vss ${nmos} ${width} M=2
${prefix}p2 b vclk2 a vdd ${pmos} ${mir} M=2
${prefix}n3 vout1 vclk1 b vss ${nmos} ${width} M=2
${prefix}p3 vout1 vclk2 b vdd ${pmos} ${mir} M=2
Ca a vss 100f
Cb b vss 200f
Chold vout1 vss 1p
.ends isolated_hold_bank
