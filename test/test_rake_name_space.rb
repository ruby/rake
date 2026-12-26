# frozen_string_literal: true
require File.expand_path("../helper", __FILE__)

class TestRakeNameSpace < Rake::TestCase # :nodoc:

  class TM # :nodoc:
    include Rake::TaskManager
  end

  def test_namespace_creation
    mgr = TM.new
    ns = Rake::NameSpace.new(mgr, [])
    refute_nil ns
  end

  def test_namespace_lookup
    mgr = TM.new
    ns = mgr.in_namespace("n") do
      mgr.define_task(Rake::Task, "t")
    end

    refute_nil ns["t"]
    assert_equal mgr["n:t"], ns["t"]
  end

  def test_namespace_reports_tasks_it_owns
    mgr = TM.new
    nns = nil
    ns = mgr.in_namespace("n") do
      mgr.define_task(Rake::Task, :x)
      mgr.define_task(Rake::Task, :y)
      nns = mgr.in_namespace("nn") do
        mgr.define_task(Rake::Task, :z)
      end
    end
    mgr.in_namespace("m") do
      mgr.define_task(Rake::Task, :x)
    end

    assert_equal ["n:nn:z", "n:x", "n:y"],
      ns.tasks.map(&:name)
    assert_equal ["n:nn:z"], nns.tasks.map(&:name)
  end

  def test_namespace_matches_a_literal_dot
    mgr = TM.new
    ns = mgr.in_namespace("api.v1") do
      mgr.define_task(Rake::Task, :build)
    end
    mgr.in_namespace("api-v1") do
      mgr.define_task(Rake::Task, :deploy)
    end

    assert_equal ["api.v1:build"], ns.tasks.map(&:name)
  end

  def test_namespace_keeps_tasks_when_the_name_contains_plus_signs
    mgr = TM.new
    ns = mgr.in_namespace("c++") do
      mgr.define_task(Rake::Task, :compile)
    end

    assert_equal ["c++:compile"], ns.tasks.map(&:name)
  end

  def test_scope
    mgr = TM.new

    scope = Rake::LinkedList.new "b"
    scope = scope.conj "a"

    ns = Rake::NameSpace.new mgr, scope

    assert_equal scope, ns.scope

    refute_same scope, ns.scope
  end

end
