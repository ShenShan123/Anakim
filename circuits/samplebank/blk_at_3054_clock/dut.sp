* Adapted from Analog Circuits SKY130. analogtobi_3054, clock. See docs/blocks.md.
.subckt blk_at_3054_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n12 n12 vss vss ${nmos} ${width}
${prefix}3 vout1 n12 n8 n13 ${pmos} ${mir}
${prefix}4 n12 vss n8 n13 ${pmos} ${mir}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n10 vss vss ${nmos} ${width}
${prefix}7 n9 n9 vdd vdd ${pmos} ${mir}
R8 vdd n10 10k
${prefix}9 n14 n10 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}13 vin1 n15 n11 vss ${nmos} ${width}
${prefix}14 n11 n16 n12 vss ${nmos} ${width}
C15 n12 vout1 1p
C16 n11 vss 1p
${prefix}17 vss n6 n15 vss ${nmos} ${width}
${prefix}18 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}19 n6 vclk1 vss vss ${nmos} ${width}
${prefix}20 vdd n6 n15 vdd ${pmos} ${mir}
${prefix}21 vss n7 n16 vss ${nmos} ${width}
${prefix}22 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vclk2 vss vss ${nmos} ${width}
${prefix}24 vdd n7 n16 vdd ${pmos} ${mir}
.ends blk_at_3054_clock
