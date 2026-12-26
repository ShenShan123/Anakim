* Adapted from Analog Circuits SKY130. analogtobi_0293, core. See docs/blocks.md.
.subckt blk_at_0293 ib1 ib2 ib3 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vb1 ib1 vss ${nmos} ${width}
${prefix}2 vout2 vb1 ib2 vss ${nmos} ${width}
R3 vdd vout1 10k
R4 vdd vout2 10k
${prefix}5 ib1 vin1 ib3 vdd ${pmos} ${mir}
${prefix}6 ib2 vin2 ib3 vdd ${pmos} ${mir}
.ends blk_at_0293
