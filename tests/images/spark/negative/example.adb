-- SPDX-License-Identifier: MPL-2.0
procedure Example with SPARK_Mode is
   X : constant Integer := 1;
begin
   pragma Assert (X = 2);
end Example;
