* Adapted from Analog Circuits SKY130. analogtobi_1074, core. See docs/blocks.md.
.subckt blk_at_1074 vclk1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vdd n9 n14 vdd ${nmos} ${width}
${prefix}2 vdd n14 n9 vdd ${nmos} ${width}
${prefix}3 n13 n12 vss vss ${nmos} ${width}
${prefix}4 n10 n8 vss vss ${nmos} ${width}
${prefix}5 vout1 n8 vss vss ${nmos} ${width}
${prefix}6 vout2 n12 vss vss ${nmos} ${width}
${prefix}7 vout2 vout1 vss vss ${nmos} ${width}
${prefix}8 vout1 vout2 vss vss ${nmos} ${width}
${prefix}9 n12 vin2 n11 vss ${nmos} ${width}
${prefix}10 n8 vin1 n11 vss ${nmos} ${width}
${prefix}11 n11 vclk1 vss vss ${nmos} ${width}
C12 n9 vss 1p
C13 n14 vclk2 1p
C14 n9 vclk1 1p
${prefix}15 n13 n12 n9 n9 ${pmos} ${mir}
${prefix}16 n10 n8 n9 n9 ${pmos} ${mir}
${prefix}17 vout2 vout1 n13 n9 ${pmos} ${mir}
${prefix}18 vout1 vout2 n10 n9 ${pmos} ${mir}
${prefix}19 n12 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n8 vclk1 vdd vdd ${pmos} ${mir}
.ends blk_at_1074
