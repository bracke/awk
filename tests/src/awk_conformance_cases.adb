with Awk_CLI;
with Awk_CLI.Testing;
with Project_Tools.Files;

package body Awk_Conformance_Cases is
   function Id (Index : Positive) return String is
   begin
      case Index is
         when 1 =>
            return "AWK-CONF-PRINT-001";
         when 2 =>
            return "AWK-CONF-FIELDS-001";
         when 3 =>
            return "AWK-CONF-ASSIGNMENT-001";
         when 4 =>
            return "AWK-CONF-REDIRECTION-001";
         when 5 =>
            return "AWK-CONF-GETLINE-001";
         when others =>
            raise Constraint_Error;
      end case;
   end Id;

   function Status (Index : Positive) return String is
      pragma Unreferenced (Index);
   begin
      return "Supported";
   end Status;

   function Case_Name (Index : Positive) return String is
   begin
      case Index is
         when 1 =>
            return "print_record";
         when 2 =>
            return "print_first_field";
         when 3 =>
            return "runtime_assignment";
         when 4 =>
            return "append_redirection";
         when 5 =>
            return "command_getline";
         when others =>
            raise Constraint_Error;
      end case;
   end Case_Name;

   function Matches_Expected (Index : Positive) return Boolean is
      use type Awk_CLI.Exit_Code;
      package Harness renames Awk_CLI.Testing;
      Context : Awk_CLI.Invocation_Context;
      Expected : constant String := Project_Tools.Files.Read_Raw_File ("conformance/" & Expected_File (Index));
   begin
      case Index is
         when 1 | 2 =>
            Harness.Add_Argument (Context, (if Index = 1 then "{ print }" else "{ print $1 }"));
            Harness.Set_Standard_Input (Context, "one two" & ASCII.LF & "three four" & ASCII.LF);
         when 3 =>
            Harness.Add_Argument (Context, "BEGIN { print ARGV[1] }");
            Harness.Add_Argument (Context, "name=value");
         when 4 =>
            Harness.Add_Argument (Context, "BEGIN { print ""saved"" >> ""out.txt"" }");
            Harness.Add_File (Context, "out.txt", "old" & ASCII.LF);
         when 5 =>
            Harness.Add_Argument (Context, "BEGIN { ""printf x"" | getline value; print value }");
            Harness.Add_Command_Output (Context, "printf x", "x");
         when others =>
            raise Constraint_Error;
      end case;
      if Awk_CLI.Run (Context) /= 0 or else Harness.Standard_Error (Context) /= "" then
         return False;
      end if;
      if Index = 4 then
         return Harness.Standard_Output (Context) = "" and then Harness.Written_File_Count (Context) = 1
           and then Harness.Written_File_Append (Context, 1)
           and then Harness.Written_File_Name (Context, 1) = "out.txt"
           and then Harness.Written_File_Content (Context, 1) = Expected;
      end if;
      return Harness.Written_File_Count (Context) = 0 and then Harness.Standard_Output (Context) = Expected;
   end Matches_Expected;

   function Expected_File (Index : Positive) return String is
   begin
      case Index is
         when 1 =>
            return "expected/print_record.txt";
         when 2 =>
            return "expected/print_first_field.txt";
         when 3 =>
            return "expected/runtime_assignment.txt";
         when 4 =>
            return "expected/append_redirection.txt";
         when 5 =>
            return "expected/command_getline.txt";
         when others =>
            raise Constraint_Error;
      end case;
   end Expected_File;

   function Reference (Index : Positive) return String is
   begin
      case Index is
         when 1 =>
            return "basic print through awklib";
         when 2 =>
            return "field processing through awklib";
         when 3 =>
            return "positional runtime assignment supported";
         when 4 =>
            return "append redirection supported through awklib streaming callbacks";
         when 5 =>
            return "command getline supported through awklib callback";
         when others =>
            raise Constraint_Error;
      end case;
   end Reference;

   function Manifest_Line (Index : Positive) return String is
     (Id (Index) & "|" & Status (Index) & "|" & Case_Name (Index) & "|"
      & Expected_File (Index) & "|" & Reference (Index));
end Awk_Conformance_Cases;
