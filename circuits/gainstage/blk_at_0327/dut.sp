* Adapted from Analog Circuits SKY130. analogtobi_0327, core. See docs/blocks.md.
.subckt blk_at_0327 ib1 ib2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n8 vin2 ib2 vss ${nmos} ${width}
${prefix}2 vout1 vin2 ib1 vss ${nmos} ${width}
${prefix}3 vout2 vin1 ib1 vss ${nmos} ${width}
${prefix}4 n9 vin1 ib2 vss ${nmos} ${width}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}8 vout2 n8 vdd vdd ${pmos} ${mir}
C9 vout1 vss 1p
C10 vout2 vss 1p
.ends blk_at_0327
